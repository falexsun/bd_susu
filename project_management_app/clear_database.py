# -*- coding: utf-8 -*-
"""
Скрипт для полной очистки всех данных из базы данных
"""

from database import get_db_connection

def clear_database():
    """Полностью очищает все данные из базы"""
    print("=" * 60)
    print("ПОЛНАЯ ОЧИСТКА БАЗЫ ДАННЫХ")
    print("=" * 60)

    conn = None
    try:
        conn = get_db_connection('admin_user')
        cursor = conn.cursor()

        # Удаляем все данные из таблиц
        tables = [
            'security_audit_log',
            'task_history',
            'tasks',
            'project_assignments',
            'projects',
            'employees',
            'clients'
        ]

        for table in tables:
            print(f"Очистка таблицы {table}...")
            cursor.execute(f"DELETE FROM {table};")

        conn.commit()
        cursor.close()
        conn.close()

        print("\n[OK] Все данные успешно удалены!")
        print("=" * 60)
        return True

    except Exception as e:
        if conn:
            conn.rollback()
        print(f"\n[ERROR] Ошибка: {e}")
        print("=" * 60)
        return False
    finally:
        if conn:
            conn.close()


if __name__ == '__main__':
    clear_database()
