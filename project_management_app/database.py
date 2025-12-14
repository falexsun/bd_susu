"""
Модуль для работы с базой данных PostgreSQL
Поддержка эмуляции ролей через SET ROLE
"""

import psycopg2
from psycopg2.extras import RealDictCursor
from psycopg2 import errors
from config import Config


def get_db_connection(role='admin_user'):
    """
    Создает подключение к БД с эмуляцией указанной роли

    Args:
        role (str): Название роли (admin_user, project_manager, employee_user, client_user)

    Returns:
        connection: Объект подключения к БД
    """
    try:
        conn = psycopg2.connect(
            host=Config.DB_HOST,
            port=Config.DB_PORT,
            database=Config.DB_NAME,
            user=Config.DB_USER,
            password=Config.DB_PASSWORD,
            client_encoding='UTF8'  # Явно устанавливаем кодировку UTF-8
        )

        # Устанавливаем кодировку клиента и роль
        cursor = conn.cursor()
        cursor.execute("SET CLIENT_ENCODING TO 'UTF8'")
        cursor.execute(f'SET ROLE {role}')
        cursor.close()

        return conn

    except Exception as e:
        print(f"Ошибка подключения к БД: {e}")
        raise


def execute_query(query, params=None, role='admin_user', fetch_one=False, fetch_all=True):
    """
    Выполняет SQL запрос с указанной ролью

    Args:
        query (str): SQL запрос
        params (tuple): Параметры запроса
        role (str): Роль пользователя
        fetch_one (bool): Вернуть одну строку
        fetch_all (bool): Вернуть все строки

    Returns:
        list/dict/None: Результат запроса
    """
    conn = None
    try:
        conn = get_db_connection(role)
        cursor = conn.cursor(cursor_factory=RealDictCursor)

        cursor.execute(query, params or ())

        # Если это SELECT запрос
        if query.strip().upper().startswith('SELECT') or 'RETURNING' in query.upper():
            if fetch_one:
                result = cursor.fetchone()
            elif fetch_all:
                result = cursor.fetchall()
            else:
                result = None
        else:
            # Для INSERT, UPDATE, DELETE
            conn.commit()
            result = cursor.rowcount

        cursor.close()
        return result

    except errors.InsufficientPrivilege as e:
        if conn:
            conn.rollback()
        raise Exception(f"Недостаточно прав для роли {Config.ROLES.get(role, role)}: {str(e)}")

    except errors.CheckViolation as e:
        if conn:
            conn.rollback()
        raise Exception(f"Ошибка валидации данных: {str(e)}")

    except errors.ForeignKeyViolation as e:
        if conn:
            conn.rollback()
        raise Exception(f"Ошибка внешнего ключа: {str(e)}")

    except errors.UniqueViolation as e:
        if conn:
            conn.rollback()
        raise Exception(f"Ошибка уникальности: запись уже существует")

    except Exception as e:
        if conn:
            conn.rollback()
        raise Exception(f"Ошибка выполнения запроса: {str(e)}")

    finally:
        if conn:
            conn.close()


def execute_function(func_name, params=None, role='admin_user'):
    """
    Вызывает пользовательскую функцию PostgreSQL

    Args:
        func_name (str): Имя функции
        params (tuple): Параметры функции
        role (str): Роль пользователя

    Returns:
        list: Результат выполнения функции
    """
    conn = None
    try:
        conn = get_db_connection(role)
        cursor = conn.cursor(cursor_factory=RealDictCursor)

        # Формируем строку параметров
        if params:
            placeholders = ', '.join(['%s'] * len(params))
            query = f'SELECT * FROM {func_name}({placeholders})'
            cursor.execute(query, params)
        else:
            query = f'SELECT * FROM {func_name}()'
            cursor.execute(query)

        result = cursor.fetchall()
        cursor.close()

        return result

    except Exception as e:
        raise Exception(f"Ошибка вызова функции {func_name}: {str(e)}")

    finally:
        if conn:
            conn.close()


def get_enum_values(enum_name, role='admin_user'):
    """
    Получает значения ENUM типа из БД

    Args:
        enum_name (str): Название ENUM типа
        role (str): Роль пользователя

    Returns:
        list: Список значений ENUM
    """
    query = """
        SELECT e.enumlabel
        FROM pg_type t
        JOIN pg_enum e ON t.oid = e.enumtypid
        WHERE t.typname = %s
        ORDER BY e.enumsortorder
    """

    result = execute_query(query, (enum_name,), role=role, fetch_all=True)
    return [row['enumlabel'] for row in result] if result else []


def test_connection():
    """
    Тестирует подключение к БД и вывод информации
    """
    try:
        conn = get_db_connection('admin_user')
        cursor = conn.cursor()

        cursor.execute('SELECT version()')
        version = cursor.fetchone()
        print(f"✅ Подключение успешно!")
        print(f"PostgreSQL версия: {version[0]}")

        cursor.execute('SELECT current_database(), current_user, current_role')
        info = cursor.fetchone()
        print(f"База данных: {info[0]}")
        print(f"Пользователь: {info[1]}")
        print(f"Текущая роль: {info[2]}")

        cursor.close()
        conn.close()
        return True

    except Exception as e:
        print(f"❌ Ошибка подключения: {e}")
        return False


if __name__ == '__main__':
    # Тест подключения
    test_connection()
