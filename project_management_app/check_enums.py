# -*- coding: utf-8 -*-
"""
Скрипт для проверки доступных ENUM значений в базе данных
"""

from database import get_enum_values

if __name__ == '__main__':
    print("=" * 60)
    print("ПРОВЕРКА ДОСТУПНЫХ ENUM ЗНАЧЕНИЙ")
    print("=" * 60)

    enums = {
        'project_status_enum': 'Статусы проектов',
        'task_status_enum': 'Статусы задач',
        'priority_enum': 'Приоритеты',
        'project_role_enum': 'Роли в проекте'
    }

    for enum_name, label in enums.items():
        try:
            values = get_enum_values(enum_name, role='admin_user')
            print(f"\n{label} ({enum_name}):")
            for i, value in enumerate(values, 1):
                print(f"  {i}. {value}")
        except Exception as e:
            print(f"\n[ERROR] {label}: {e}")

    print("\n" + "=" * 60)
