import psycopg
from dotenv import load_dotenv
import os

load_dotenv()

CONN = (
    f"host={os.getenv('PG_DST_HOST')} "
    f"port={os.getenv('PG_DST_PORT')} "
    f"dbname={os.getenv('PG_DST_DB')} "
    f"user={os.getenv('PG_DST_USER')} "
    f"password={os.getenv('PG_DST_PASSWORD')}"
)

# Умный путь: ищет файл в той же папке, где лежит сам этот скрипт
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
FILE_PATH = os.path.join(SCRIPT_DIR, "logins.csv")


def main():
    print(f"Подключение к базе данных...")
    try:
        conn = psycopg.connect(CONN)
    except Exception as e:
        print(f"❌ Ошибка подключения: {e}")
        return

    # ВАЖНО: Если в CSV ПЕРВАЯ СТРОКА содержит названия колонок, оставь слово HEADER.
    # Если в CSV сразу идут данные, удали слово HEADER из этой строки.
    copy_sql = """
        COPY bronze.etl_dash_logins
        FROM STDIN 
        WITH (FORMAT CSV, DELIMITER ';', HEADER)
    """

    print(f"Загрузка файла: {FILE_PATH}")

    if not os.path.exists(FILE_PATH):
        print(f"❌ Файл не найден по пути: {FILE_PATH}")
        conn.close()
        return

    try:
        # 'rb' (read binary) - самый быстрый и надежный способ для psycopg
        with open(FILE_PATH, mode='rb') as f:
            with conn.cursor().copy(copy_sql) as copy:
                # Читаем файл чанками по 1 МБ. Это экономит оперативную память
                # и работает в 10-50 раз быстрее, чем построчное чтение
                while chunk := f.read(1024 * 1024):
                    copy.write(chunk)

        conn.commit()
        print(f"✅ Готово! Данные успешно загружены!")

    except psycopg.Error as e:
        conn.rollback()
        print(f"❌ Ошибка при загрузке данных: {e}")
    except Exception as e:
        print(f"❌ Неожиданная ошибка: {e}")
    finally:
        conn.close()


if __name__ == '__main__':
    main()
