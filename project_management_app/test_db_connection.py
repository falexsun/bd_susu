"""
Скрипт для проверки подключения к базе данных и отображения текущего состояния
"""

from database import get_db_connection, execute_query
from config import Config

def test_connection():
    """Тестирует подключение к БД"""
    print("=" * 60)
    print("ПРОВЕРКА ПОДКЛЮЧЕНИЯ К БАЗЕ ДАННЫХ")
    print("=" * 60)

    try:
        conn = get_db_connection('admin_user')
        cursor = conn.cursor()

        cursor.execute('SELECT version()')
        version = cursor.fetchone()
        print(f"[OK] Подключение успешно!")
        print(f"PostgreSQL версия: {version[0][:50]}...")

        cursor.execute('SELECT current_database(), current_user, current_role')
        info = cursor.fetchone()
        print(f"База данных: {info[0]}")
        print(f"Пользователь: {info[1]}")
        print(f"Текущая роль: {info[2]}")

        cursor.close()
        conn.close()

        print("\n" + "=" * 60)
        print("ПРОВЕРКА НАЛИЧИЯ ДАННЫХ В ТАБЛИЦАХ")
        print("=" * 60)

        # Проверяем количество записей в каждой таблице
        tables = {
            'clients': 'Клиенты',
            'employees': 'Сотрудники',
            'projects': 'Проекты',
            'project_assignments': 'Назначения на проекты',
            'tasks': 'Задачи',
            'task_history': 'История изменений задач'
        }

        for table, label in tables.items():
            try:
                result = execute_query(
                    f'SELECT COUNT(*) as count FROM {table}',
                    role='admin_user',
                    fetch_one=True
                )
                count = result['count'] if result else 0
                status = "[OK]" if count > 0 else "[!!]"
                print(f"{status} {label:30} : {count} записей")
            except Exception as e:
                print(f"[ERROR] {label:30} : Ошибка - {str(e)}")

        print("=" * 60)
        return True

    except Exception as e:
        print(f"[ERROR] Ошибка подключения: {e}")
        print("=" * 60)
        return False


if __name__ == '__main__':
    test_connection()
