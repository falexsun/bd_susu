# -*- coding: utf-8 -*-
"""
Скрипт для проверки клиентов в базе данных
"""

from database import get_db_connection

def check_clients():
    """Проверяет клиентов в БД"""
    print("=" * 60)
    print("ПРОВЕРКА КЛИЕНТОВ В БАЗЕ ДАННЫХ")
    print("=" * 60)

    conn = None
    try:
        conn = get_db_connection('admin_user')
        cursor = conn.cursor()

        # Проверяем текущую роль
        cursor.execute("SELECT current_user, current_role, session_user")
        role_info = cursor.fetchone()
        print(f"\nТекущий пользователь: {role_info[0]}")
        print(f"Текущая роль: {role_info[1]}")
        print(f"Сессионный пользователь: {role_info[2]}\n")

        # Проверяем клиентов
        cursor.execute("SELECT * FROM clients ORDER BY id_client")
        clients = cursor.fetchall()

        print(f"Найдено клиентов: {len(clients)}\n")

        for client in clients:
            print(f"ID: {client[0]}, Компания: {client[1]}, Email: {client[2]}")

        cursor.close()
        conn.close()

        print("\n" + "=" * 60)
        return True

    except Exception as e:
        print(f"\n[ERROR] Ошибка: {e}")
        import traceback
        traceback.print_exc()
        return False
    finally:
        if conn:
            conn.close()


if __name__ == '__main__':
    check_clients()
