import sys
from dotenv import load_dotenv
import argparse
import logging
import os
import psycopg
import yaml
from datetime import datetime, timedelta
from concurrent.futures import ThreadPoolExecutor, as_completed
'''
Ежедневно (после Bronze):
┌─────────────────────────────────────────┐
│ 1. Очистка: удалить ВЕСЬ текущий месяц │
│    WHERE date >= '2026-11-01'          │
│          AND date < '2026-12-01'       │
─────────────────────────────────────────┤
│ 2. Загрузка: ВЕСЬ текущий месяц        │
│    из Bronze (полный месяц заново)     │
─────────────────────────────────────────┘
'''
# Loading passwords from .env file
load_dotenv()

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

# === LOGGING SETTINGS ===
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('/home/ubnuser/dwh_loaderf.log', encoding='utf-8'),
              logging.StreamHandler()
              ]
)
def safe_print(message):
    logging.info(message)

# === YAML LOADING & EXPANDING ===
def load_config(yaml_file_path):
    """Reading YAML and expands the list of tables for each source."""
    with open(yaml_file_path, 'r', encoding='utf-8') as file:
        return yaml.safe_load(file).get('tables', [])

# === QUERIES PREPARATION ===
def prepare_tasks(table_config, date_from, date_to):
    """Adding dates to SQL queries and preparing tasks"""
    tasks = []
    for t in table_config:
        # Replacing placeholders of dates in SQL queries
        query = t['select_query'].format(date_from=date_from, date_to=date_to)

        tasks.append({
            "name": t['name'],
            "target_table": t['target_table'],
            "date_column": t.get('date_column'),
            "select_query": query
        })
    return tasks

# === TRUNCATE (для режима FULL) ===
def truncate_tables(tasks):
    """Полная очистка таблиц через TRUNCATE (мгновенно и без логов)"""
    safe_print("🧹 Режим FULL: Полная очистка таблиц (TRUNCATE)...")
    with psycopg.connect(DST_CONN) as conn:
        with conn.cursor() as cur:
            for task in tasks:
                table = task['target_table']
                safe_print(f" -> Очистка {table}...")
                # TRUNCATE мгновенно удаляет все строки.
                # CASCADE добавлен на случай, если есть зависимые объекты, но обычно достаточно просто TRUNCATE
                cur.execute(f"TRUNCATE TABLE {table}")
        conn.commit()
    safe_print("✅ Полная очистка завершена успешно.")

# === DELETE ===
def clean_tables(tasks, date_from, date_to):
    """Deleting date for selected period of time before uploading"""
    safe_print(f"Начало очистки данных с {date_from} по {date_to}...")
    # Using 1 connection for speeding up the process of deletion
    with psycopg.connect(DST_CONN) as conn:
        with conn.cursor() as cur:
            for task in tasks:
                table = task['target_table']
                date_col = task['date_column']

                if date_col:
                    delete_query = f"DELETE FROM {table} WHERE {date_col} >= %s AND {date_col} < %s"
                    safe_print(f" -> Очистка {table}...")
                    cur.execute(delete_query, (date_from, date_to))
                else:
                    safe_print(f"  ⚠ {table} нет date_column, пропускаем очистку (будет дублирование!)")
        conn.commit()
    safe_print("✅ Очистка завершена успешно.")

# === LOAD TABLE ===
def load_table(task):
    """Загружает одну таблицу. Каждый поток создаёт свои подключения к БД."""
    name = task["name"]
    target_table = task["target_table"]
    select_query = task["select_query"]

    start_time = datetime.now()
    safe_print(f"[{start_time:%H:%M:%S}] ▶ Старт загрузки: {name}")

    try:
        # Each stream will have its own connection
        with psycopg.connect(DST_CONN) as conn:
            with conn.cursor() as cur:
                insert_query = f"INSERT INTO {target_table} {select_query}"
                cur.execute(insert_query)
                rows_loaded = cur.rowcount

            conn.commit()

        duration = datetime.now() - start_time
        safe_print(f"[{datetime.now():%H:%M:%S}] ✅ {name}: ГОТОВО. {rows_loaded:,} строк за {duration}")
        return (name, True, rows_loaded, None)

    except Exception as e:
        safe_print(f"[{datetime.now():%H:%M:%S}] ❌ {name}: ОШИБКА - {e}")
        return (name, False, 0, str(e))

# === MAIN ===
def main():
    parser = argparse.ArgumentParser(description='Load data from Bronze to Silver.')
    parser.add_argument('--mode', choices=['full', 'incremental'], default='incremental', help='full: полная перезагрузка (TRUNCATE), incremental: загрузка за период (DELETE)')
    parser.add_argument('--date-from', type=str, default=None, help='Начальная дата (YYYY-MM-DD)')
    parser.add_argument('--date-to', type=str, default=None, help='Конечная дата (YYYY-MM-DD)')
    parser.add_argument('--config', type=str, default='dwh_tables_silver.yml', help='Путь к YAML конфигу')
    args = parser.parse_args()

    # 1. Defining the period
    if args.date_from and args.date_to:
        date_from = args.date_from
        date_to = args.date_to
    else:
        today = datetime.now().date()
        tomorrow = today + timedelta(days=1)  # Берем завтра, чтобы захватить весь сегодняшний день

        if args.mode == 'full':
            # ДЛЯ ПЕРВОЙ ЗАГРУЗКИ: берем данные с "начала времен"
            date_from = '2000-01-01'
            date_to = str(tomorrow)
            safe_print("⚠️ Режим FULL: даты автоматически установлены с 2000-01-01 по завтра")
        else:
            # ДЛЯ ЕЖЕДНЕВНОЙ ЗАГРУЗКИ: берем вчера и сегодня
            yesterday = today - timedelta(days=1)
            date_from = str(yesterday)
            date_to = str(tomorrow)

    safe_print(f"{'=' * 60}")
    safe_print(f"Режим: {args.mode}")
    safe_print(f"Период: {date_from} по {date_to}")
    safe_print(f"{'=' * 60}")

    # 2. Reading the configuration
    raw_tables = load_config(args.config)
    tasks = prepare_tasks(raw_tables, date_from, date_to)
    safe_print(f"Найдено задач для выполнения: {len(tasks)}\n")

    # 3. Cleaning (ИСПРАВЛЕНО: теперь FULL реально работает)
    if args.mode == 'full':
        truncate_tables(tasks)
    else:
        clean_tables(tasks, date_from, date_to)

    # 4. Parallel loading
    results = []
    safe_print(f"\n🚀 Запуск параллельной загрузки ({MAX_WORKERS} потоков)...")

    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as executor:
        future_to_task = {executor.submit(load_table, task): task for task in tasks}
        for future in as_completed(future_to_task):
            results.append(future.result())

    # 5. Final report
    safe_print(f"\n{'=' * 60}")
    safe_print("FINAL REPORT")
    safe_print(f"{'=' * 60}")

    success_count = sum(1 for r in results if r[1])
    total_rows = sum(r[2] for r in results)

    for name, success, rows, error in results:
        status = "✅ OK" if success else "❌ FAIL"
        safe_print(f"{name:<30} {status:<8} {rows:>10,} строк")
        if error:
            safe_print(f"   Error: {error}")

    safe_print("_" * 60)
    safe_print(f"Success: {success_count} / {len(tasks)}")
    safe_print(f"Total loaded rows: {total_rows:,}")
    safe_print(f"{'=' * 60}\n")

if __name__ == "__main__":
    main()
