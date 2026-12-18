import sys
from dotenv import load_dotenv
import argparse
import logging
import os
import csv
import io
import psycopg
import pyodbc
import yaml
import threading
from datetime import datetime, timedelta
from concurrent.futures import ThreadPoolExecutor, as_completed

def parse_args():
    parser = argparse.ArgumentParser(description='Load and expand tables from a YAML file.')
    parser.add_argument('--mode', choices=['full', 'daily'], default='full', help='full: полная загрузка, daily: загрузка за вчера')
    parser.add_argument('--date-from', type=str, default=None, help='Начальная дата (YYYY-MM-DD). Если не указана, используется вчера')
    parser.add_argument('--date-to', type=str, default=None, help='Конечная дата (YYYY-MM-DD). Если не указана, используется сегодня')
    return parser.parse_args()


# Loading passwords from .env file
load_dotenv()

# === CONNECT TO SOURCE (MS SQL via ODBC) ===
DRIVER = "{ODBC Driver 17 for SQL Server}"

def build_mssql_conn(host, port, db, user, pwd):
    return f"DRIVER={DRIVER};SERVER={host},{port};DATABASE={db};UID={user};PWD={pwd};Encrypt=no;"

SRC_CONN_DF = build_mssql_conn(
    os.getenv('MSSQL_SRC_HOST_DF'), os.getenv('MSSQL_SRC_PORT_DF'),
    os.getenv('MSSQL_SRC_DB_DF'), os.getenv('MSSQL_SRC_USER_DF'),
    os.getenv('MSSQL_SRC_PASSWORD_DF')
)
SRC_CONN_DP = build_mssql_conn(
    os.getenv('MSSQL_SRC_HOST_DP'), os.getenv('MSSQL_SRC_PORT_DP'),
    os.getenv('MSSQL_SRC_DB_DP'), os.getenv('MSSQL_SRC_USER_DP'),
    os.getenv('MSSQL_SRC_PASSWORD_DP')
)
SRC_CONN_KZ = build_mssql_conn(
    os.getenv('MSSQL_SRC_HOST_KZ'), os.getenv('MSSQL_SRC_PORT_KZ'),
    os.getenv('MSSQL_SRC_DB_KZ'), os.getenv('MSSQL_SRC_USER_KZ'),
    os.getenv('MSSQL_SRC_PASSWORD_KZ')
)

# Aliases
SRC_CONNECTIONS = {
    'DF': SRC_CONN_DF,
    'DP': SRC_CONN_DP,
    'KZ': SRC_CONN_KZ
}

# === CONNECT TO DESTINATION (PostgreSQL) ===
DST_CONN = (
    f"host={os.getenv('PG_DST_HOST')} "
    f"port={os.getenv('PG_DST_PORT')} "
    f"dbname={os.getenv('PG_DST_DB')} "
    f"user={os.getenv('PG_DST_USER')} "
    f"password={os.getenv('PG_DST_PASSWORD')}"
)

# 4 Streams is enough
MAX_WORKERS = 4

# === YAML LOADING & EXPANDING ===
def load_and_expand_config(yaml_file_path):
    """Reading YAML and expands the list of tables for each source."""
    with open(yaml_file_path, 'r', encoding='utf-8') as file:
        raw_tables = yaml.safe_load(file)['tables']

    expanded_tables = []

    for table in raw_tables:
        # Taking the list of sources
        sources = table.pop('sources')

        # Dedicated task for each source
        for src in sources:
            task = table.copy()
            task['source'] = src
            task['name'] = f"{table['name']} ({src})"
            expanded_tables.append(task)

    return expanded_tables

# === SQL AND COPY BUILDING ===
def build_queries(table_config, date_from, date_to):
    source = table_config['source']  # DF, DP или KZ

    # === ВАРИАНТ 1: custom_select (полный запрос как есть) ===
    if 'custom_select' in table_config:
        select_query = table_config['custom_select']

    # === ВАРИАНТ 2: Обычный SELECT с флагом (sources_config + source_table) ===
    elif 'sources_config' in table_config and 'source_table' in table_config:
        sources_config = table_config['sources_config']
        source_cfg = sources_config.get(source, {})
        flag_value = source_cfg.get('flag', 'UNKNOWN')

        source_table = table_config['source_table']
        source_alias = table_config.get('source_alias', '')
        from_clause = f"{source_table} {source_alias}" if source_alias else source_table

        # Колонки SELECT (заменяем @Flag на константу)
        src_columns = []
        for col in table_config['columns']:
            if col['source'] == '@Flag':
                src_columns.append(f"'{flag_value}' AS [FLAG]")
            else:
                src_columns.append(col['source'])

        select_query = f"SELECT {', '.join(src_columns)} FROM {from_clause}"

        # WHERE (если есть)
        if 'where_clauses' in table_config:
            select_query += f" WHERE {' AND '.join(table_config['where_clauses'])}"
        elif 'where_clause' in table_config:
            select_query += f" WHERE {table_config['where_clause']}"

    # === ВАРИАНТ 3: Обычный SELECT без флага ===
    else:
        source_table = table_config['source_table']
        source_alias = table_config.get('source_alias', '')
        from_clause = f"{source_table} {source_alias}" if source_alias else source_table

        # JOIN'ы
        if 'joins' in table_config:
            for join in table_config['joins']:
                alias = f" {join.get('alias', '')}" if join.get('alias') else ''
                from_clause += f" {join['type']} {join['table']}{alias} ON {join['on']}"

        # Колонки SELECT
        src_columns = [col['source'] for col in table_config['columns']]
        select_query = f"SELECT {', '.join(src_columns)} FROM {from_clause}"

        # WHERE
        if 'where_clauses' in table_config:
            select_query += f" WHERE {' AND '.join(table_config['where_clauses'])}"
        elif 'where_clause' in table_config:
            select_query += f" WHERE {table_config['where_clause']}"

        # GROUP BY
        if 'group_by' in table_config:
            select_query += f" GROUP BY {', '.join(table_config['group_by'])}"
    if '{date_from}' in select_query:
        select_query = select_query.replace('{date_from}', str(date_from))

    if '{date_to}' in select_query:
        select_query = select_query.replace('{date_to}', str(date_to))

    # === COPY запрос (одинаковый для всех вариантов) ===
    dst_columns = [col['target'] for col in table_config['columns']]
    copy_query = f"""
        COPY {table_config['target_table']}
        ({', '.join(dst_columns)})
        FROM STDIN WITH (FORMAT CSV)
    """

    return {
        "name": table_config['name'],
        "source": source,
        "select": select_query,
        "copy": copy_query,
        "batch_log": table_config.get('log_batch_size', 200000),
    }

# === THREAD-SAFE PRINT ===
print_lock = threading.Lock()

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s %(levelname)s - %(message)s',
    handlers=[logging.FileHandler('/home/ubnuser/dwh_loaderf.log'),
              logging.StreamHandler()
              ],
)

def safe_print(message):
    with print_lock:
        print(message, flush=True)
        logging.info(message)

def test_connections():
    safe_print("Tedting connections...")
    for name, conn_str in SRC_CONNECTIONS.items():
        try:
            conn = pyodbc.connect(conn_str)
            conn.close()
            safe_print(f"  ✅ {name}: OK")
        except Exception as e:
            safe_print(f"  ❌ {name}: {e}")
            raise
    try:
        conn = psycopg.connect(DST_CONN)
        conn.close()
        safe_print("  ✅ PostgreSQL: OK")
    except Exception as e:
        safe_print(f"  ❌ PostgreSQL: {e}")
        raise

# === DELETE ===
def clean_tables(tables_to_load, mode, date_from, date_to):
    conn_dst = psycopg.connect(DST_CONN)
    try:
        uniq_tables = set()
        for t in tables_to_load:
            table_name = t["copy"].split("COPY ")[1].split("(")[0].strip()
            uniq_tables.add((table_name, t.get('date_column')))

        if mode == 'full':
            safe_print("TRUNCATING ALL TABLES")
            for table_name, _ in uniq_tables:
                safe_print(f" -> TRUNCATE TABLE {table_name}...")
                with conn_dst.cursor() as cur:
                    cur.execute(f"TRUNCATE TABLE {table_name}")
        else:  # daily
            safe_print(f"DELETING DATA FROM {date_from} TO {date_to}")
            for table_name, date_col in uniq_tables:
                if date_col:
                    safe_print(
                        f" -> DELETE FROM {table_name} WHERE {date_col} >= '{date_from}' AND {date_col} < '{date_to}'")
                    with conn_dst.cursor() as cur:
                        cur.execute(
                            f"DELETE FROM {table_name} WHERE {date_col} >= '{date_from}' AND {date_col} < '{date_to}'")
                else:
                    safe_print(f"  ⚠ {table_name}: no date_column, skipping DELETE...")

        conn_dst.commit()
        safe_print("✅ Clean completed successfully")

    except Exception as e:
        conn_dst.rollback()
        safe_print(f"❌ Clean failed: {e}")
        raise  # ← ВАЖНО! Останавливаем скрипт, если очистка не удалась
    finally:
        conn_dst.close()

# === LOAD TABLE ===
def load_table(table_config):
    """Загружает одну таблицу. Каждый поток создаёт свои подключения к БД."""
    name = table_config["name"]
    source = table_config["source"]
    batch_log = table_config.get("batch_log", 200000)
    start_time = datetime.now()

    safe_print(f"[{start_time:%H:%M:%S}] ▶ START loading: {name} (from {source})")

    conn_src = pyodbc.connect(SRC_CONNECTIONS[source])
    conn_dst = psycopg.connect(DST_CONN)

    try:
        cur_src = conn_src.cursor()
        cur_src.arraysize = 50000
        cur_src.execute(table_config["select"])

        rows_loaded = 0

        # Открываем COPY в PostgreSQL
        with conn_dst.cursor().copy(table_config["copy"]) as copy:
            while True:
                rows = cur_src.fetchmany(cur_src.arraysize)
                if not rows:
                    break

                # Форматируем строки в CSV через модуль csv
                output = io.StringIO()
                writer = csv.writer(
                    output,
                    quoting=csv.QUOTE_MINIMAL,
                    lineterminator='\n'  # Важно: PostgreSQL ожидает \n, не \r\n
                )

                for row in rows:
                    # Преобразуем None в пустые строки для CSV
                    processed_row = ['' if v is None else v for v in row]
                    writer.writerow(processed_row)

                # Записываем все строки батча сразу
                copy.write(output.getvalue().encode('utf-8'))

                rows_loaded += len(rows)

                if rows_loaded % batch_log == 0:
                    safe_print(f" -> {name}: {rows_loaded:,} rows loaded")

        conn_dst.commit()
        cur_src.close()

        duration = datetime.now() - start_time
        safe_print(f"[{datetime.now():%H:%M:%S}] ✅ {name}: DONE. {rows_loaded:,} rows in {duration}")
        return (name, True, rows_loaded, None)

    except Exception as e:
        conn_dst.rollback()
        safe_print(f"[{datetime.now():%H:%M:%S}]  {name}: FAILED - {e}")
        return (name, False, 0, str(e))

    finally:
        conn_src.close()
        conn_dst.close()


# === MAIN ===
def main():
    test_connections()
    start_time = datetime.now()
    args = parse_args()

    #defining the period
    if args.date_from and args.date_to:
        try:
            date_from = datetime.strptime(args.date_from, '%Y-%m-%d').date()
            date_to = datetime.strptime(args.date_to, '%Y-%m-%d').date()
        except ValueError:
            safe_print("❌ Invalid date format. Use YYYY-MM-DD")
            return
    else:
        today = datetime.now().date()
        tomorrow = today + timedelta(days=1)

        if args.mode == 'full':
            date_from = datetime.strptime('2026-01-01', '%Y-%m-%d').date()
            date_to = tomorrow
            safe_print("⚠️ Режим FULL: даты автоматически установлены с 2026-01-01 по завтра")
        else:
            yesterday = today - timedelta(days=1)
            date_from = yesterday
            date_to = tomorrow

    if date_to <= date_from:
        safe_print("❌ date_to must be greater than date_from")
        return

    safe_print(f"Mode: {args.mode}")
    safe_print(f"Period: {date_from} to {date_to}")

    # 1. Loading and extracting YAML
    raw_tables = load_and_expand_config('dwh_tables_bronze.yml')

    # 2. Building SQL- queries
    TABLES_TO_LOAD = [build_queries(t, date_from, date_to) for t in raw_tables]
    total_tables = len(TABLES_TO_LOAD)

    safe_print(f"\n{'=' * 70}")
    safe_print(f"[{start_time:%H:%M:%S}] Starting migration of {total_tables} tasks")
    safe_print(f"Sources: {list(SRC_CONNECTIONS.keys())}")
    safe_print(f"Parallel workers: {MAX_WORKERS}")
    safe_print(f"{'=' * 70}\n")

    # 3. TRUNCATE (transferring the list of tables)
    clean_tables(TABLES_TO_LOAD, args.mode, date_from, date_to)

    # 4. Parallel load
    results = []
    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as executor:
        future_to_table = {
            executor.submit(load_table, table_config): table_config
            for table_config in TABLES_TO_LOAD
        }
        for future in as_completed(future_to_table):
            result = future.result()
            results.append(result)

    # === FINAL REPORT ===
    end_time = datetime.now()
    duration = end_time - start_time

    table_order = {t["name"]: i for i, t in enumerate(TABLES_TO_LOAD)}
    results.sort(key=lambda x: table_order[x[0]])

    safe_print(f"\n{'=' * 70}")
    safe_print("FINAL REPORT")
    safe_print(f"{'=' * 70}")
    safe_print(f"Total duration: {duration}")
    safe_print(f"{'Table':<40} {'Source':<8} {'Status':<8} {'Rows':<15}")
    safe_print("-" * 70)

    success_count = 0
    total_rows = 0
    for name, success, rows, error in results:
        source = next(t["source"] for t in TABLES_TO_LOAD if t["name"] == name)
        status = "OK" if success else "FAIL"
        safe_print(f"{name:<40} {source:<8} {status:<8} {rows:>12,}")
        if error:
            safe_print(f"   Error: {error}")
        if success:
            success_count += 1
            total_rows += rows

    safe_print("-" * 70)
    safe_print(f"Success: {success_count} / {total_tables}")
    safe_print(f"Total rows loaded: {total_rows:,}")
    safe_print(f"{'=' * 70}\n")


if __name__ == '__main__':
    main()
