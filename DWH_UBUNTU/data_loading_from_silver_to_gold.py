import psycopg
from dotenv import load_dotenv
import os
import yaml
import logging
from datetime import datetime
from concurrent.futures import ThreadPoolExecutor, as_completed

load_dotenv()

# Подключение к PostgreSQL
CONN = (
    f"host={os.getenv('PG_DST_HOST')} "
    f"port={os.getenv('PG_DST_PORT')} "
    f"dbname={os.getenv('PG_DST_DB')} "
    f"user={os.getenv('PG_DST_USER')} "
    f"password={os.getenv('PG_DST_PASSWORD')}"
)

MAX_WORKERS = 4

# Логирование
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('/home/ubnuser/dwh_gold_loader.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)


def safe_print(message):
    logging.info(message)


# === ЧТЕНИЕ YAML ===
def load_config(yaml_file_path):
    with open(yaml_file_path, 'r', encoding='utf-8') as file:
        return yaml.safe_load(file).get('tables', [])


# === ОЧИСТКА (Всегда TRUNCATE для Gold) ===
def truncate_tables(tasks):
    safe_print("🧹 Полная очистка Gold-таблиц (TRUNCATE)...")
    with psycopg.connect(CONN) as conn:
        with conn.cursor() as cur:
            for task in tasks:
                table = task['target_table']
                safe_print(f" -> TRUNCATE {table}...")
                cur.execute(f"TRUNCATE TABLE {table}")
        conn.commit()
    safe_print("✅ Очистка завершена.")


# === ЗАГРУЗКА ОДНОЙ ТАБЛИЦЫ ===
def load_table(task):
    name = task["name"]
    target_table = task["target_table"]
    select_query = task["select_query"]

    start_time = datetime.now()
    safe_print(f"[{start_time:%H:%M:%S}] ▶ Старт: {name}")

    try:
        with psycopg.connect(CONN) as conn:
            with conn.cursor() as cur:
                # Скрипт сам добавляет INSERT INTO
                insert_query = f"INSERT INTO {target_table} {select_query}"
                cur.execute(insert_query)
                rows_loaded = cur.rowcount
            conn.commit()

        duration = datetime.now() - start_time
        safe_print(f"[{datetime.now():%H:%M:%S}] ✅ {name}: {rows_loaded:,} строк за {duration}")
        return (name, True, rows_loaded, None)

    except Exception as e:
        safe_print(f"[{datetime.now():%H:%M:%S}] ❌ {name}: ОШИБКА - {e}")
        return (name, False, 0, str(e))


# === ГЛАВНАЯ ФУНКЦИЯ ===
def main():
    safe_print(f"{'=' * 60}")
    safe_print(f"Запуск полной перезагрузки Gold-слоя")
    safe_print(f"{'=' * 60}")

    # 1. Читаем конфиг
    tasks = load_config('dwh_tables_gold.yml')
    safe_print(f"Найдено задач: {len(tasks)}\n")

    # 2. Очищаем таблицы
    truncate_tables(tasks)

    # 3. Параллельная загрузка
    safe_print(f"\n🚀 Запуск загрузки ({MAX_WORKERS} потоков)...")
    results = []

    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as executor:
        future_to_task = {executor.submit(load_table, task): task for task in tasks}
        for future in as_completed(future_to_task):
            results.append(future.result())

    # 4. Отчет
    safe_print(f"\n{'=' * 60}")
    safe_print("ИТОГОВЫЙ ОТЧЕТ (Gold)")
    safe_print(f"{'=' * 60}")

    success_count = sum(1 for r in results if r[1])
    total_rows = sum(r[2] for r in results)

    for name, success, rows, error in results:
        status = "✅ OK" if success else "❌ FAIL"
        safe_print(f"{name:<40} {status:<8} {rows:>10,} строк")
        if error:
            safe_print(f"   Ошибка: {error}")

    safe_print("-" * 60)
    safe_print(f"Успешно: {success_count} / {len(tasks)}")
    safe_print(f"Всего строк: {total_rows:,}")
    safe_print(f"{'=' * 60}\n")


if __name__ == '__main__':
    main()

