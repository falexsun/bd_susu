# -*- coding: utf-8 -*-
"""
Финальный скрипт для заполнения БД
Автоматически получает реальные ID из базы данных
"""

from database import get_db_connection, get_enum_values

def final_populate():
    """Заполняет БД используя реальные ID"""
    print("=" * 60)
    print("ЗАПОЛНЕНИЕ БАЗЫ ДАННЫХ ТЕСТОВЫМИ ДАННЫМИ")
    print("=" * 60)

    # Получаем статусы
    statuses = {
        'active': get_enum_values('project_status_enum', role='admin_user')[0],
        'completed': get_enum_values('project_status_enum', role='admin_user')[1],
        'task_not_started': get_enum_values('task_status_enum', role='admin_user')[0],
        'task_in_progress': get_enum_values('task_status_enum', role='admin_user')[1],
        'task_review': get_enum_values('task_status_enum', role='admin_user')[2],
        'task_completed': get_enum_values('task_status_enum', role='admin_user')[3],
        'priority_low': get_enum_values('priority_enum', role='admin_user')[0],
        'priority_medium': get_enum_values('priority_enum', role='admin_user')[1],
        'priority_high': get_enum_values('priority_enum', role='admin_user')[2],
        'priority_critical': get_enum_values('priority_enum', role='admin_user')[3],
        'role_manager': get_enum_values('project_role_enum', role='admin_user')[0],
        'role_developer': get_enum_values('project_role_enum', role='admin_user')[1],
        'role_analyst': get_enum_values('project_role_enum', role='admin_user')[2],
        'role_tester': get_enum_values('project_role_enum', role='admin_user')[3],
        'role_designer': get_enum_values('project_role_enum', role='admin_user')[4]
    }

    conn = None
    try:
        conn = get_db_connection('admin_user')
        cursor = conn.cursor()

        # Получаем реальные ID
        cursor.execute("SELECT id_client FROM clients ORDER BY id_client")
        c_ids = [row[0] for row in cursor.fetchall()]
        print(f"\nКлиенты (ID): {c_ids}")

        cursor.execute("SELECT id_employee FROM employees ORDER BY id_employee")
        e_ids = [row[0] for row in cursor.fetchall()]
        print(f"Сотрудники (ID): {e_ids}\n")

        if len(c_ids) < 5 or len(e_ids) < 8:
            print("[ERROR] Недостаточно данных!")
            return False

        # Очищаем проекты и задачи
        print("[DELETE] Очистка проектов и задач...")
        cursor.execute("DELETE FROM task_history;")
        cursor.execute("DELETE FROM tasks;")
        cursor.execute("DELETE FROM project_assignments;")
        cursor.execute("DELETE FROM projects;")
        conn.commit()

        # Добавляем проекты (используем реальные ID)
        print("\n[ADD] Добавление проектов...")
        projects = [
            ('Разработка CRM системы', '2024-01-01', '2024-06-30', 500000, statuses['active'], c_ids[0]),
            ('Модернизация сайта', '2024-02-01', '2024-04-30', 200000, statuses['active'], c_ids[1]),
            ('Внедрение ERP', '2024-03-01', '2024-12-31', 1000000, statuses['active'], c_ids[0]),
            ('Мобильное приложение', '2024-01-15', '2024-07-15', 350000, statuses['active'], c_ids[2]),
            ('Система аналитики', '2023-10-01', '2024-01-31', 450000, statuses['completed'], c_ids[3]),
            ('Интернет-магазин', '2024-04-01', '2024-09-30', 600000, statuses['active'], c_ids[4]),
            ('Система складского учета', '2023-08-01', '2023-12-15', 300000, statuses['completed'], c_ids[1])
        ]

        project_ids = []
        for p in projects:
            cursor.execute(
                'INSERT INTO projects (project_name, start_date, end_date, budget, status, id_client) VALUES (%s, %s, %s, %s, %s, %s) RETURNING id_project',
                p
            )
            project_ids.append(cursor.fetchone()[0])
            print(f"  [OK] {p[0]}")

        conn.commit()
        print(f"[OK] Добавлено {len(project_ids)} проектов")
        print(f"ID проектов: {project_ids}")

        # Добавляем назначения
        print("\n[ADD] Добавление назначений...")
        assignments = [
            (e_ids[0], project_ids[0], statuses['role_developer'], '2024-01-01', None),
            (e_ids[1], project_ids[0], statuses['role_analyst'], '2024-01-01', None),
            (e_ids[2], project_ids[0], statuses['role_tester'], '2024-01-15', None),
            (e_ids[5], project_ids[0], statuses['role_manager'], '2024-01-01', None),
            (e_ids[3], project_ids[1], statuses['role_designer'], '2024-02-01', None),
            (e_ids[4], project_ids[1], statuses['role_developer'], '2024-02-01', None),
            (e_ids[2], project_ids[1], statuses['role_tester'], '2024-02-15', None),
            (e_ids[0], project_ids[2], statuses['role_developer'], '2024-03-01', None),
            (e_ids[1], project_ids[2], statuses['role_analyst'], '2024-03-01', None),
            (e_ids[5], project_ids[2], statuses['role_manager'], '2024-03-01', None),
            (e_ids[4], project_ids[3], statuses['role_developer'], '2024-01-15', None),
            (e_ids[6], project_ids[3], statuses['role_developer'], '2024-01-15', None),
            (e_ids[3], project_ids[3], statuses['role_designer'], '2024-01-15', None),
        ]

        for a in assignments:
            cursor.execute(
                'INSERT INTO project_assignments (id_employee, id_project, project_role, start_date, end_date) VALUES (%s, %s, %s, %s, %s)',
                a
            )

        conn.commit()
        print(f"[OK] Добавлено {len(assignments)} назначений")

        # Добавляем задачи
        print("\n[ADD] Добавление задач...")
        tasks = [
            ('Проектирование БД', 'Разработать структуру БД', statuses['task_completed'], statuses['priority_high'], '2024-01-15', project_ids[0], e_ids[1]),
            ('Разработка API', 'Создать REST API', statuses['task_in_progress'], statuses['priority_high'], '2024-03-01', project_ids[0], e_ids[0]),
            ('Интерфейс управления', 'Разработать UI', statuses['task_in_progress'], statuses['priority_medium'], '2024-03-15', project_ids[0], e_ids[0]),
            ('Email уведомления', 'Настроить email', statuses['task_not_started'], statuses['priority_medium'], '2024-04-01', project_ids[0], e_ids[0]),
            ('Тестирование', 'Тестирование системы входа', statuses['task_review'], statuses['priority_high'], '2024-02-20', project_ids[0], e_ids[2]),
            ('Дизайн главной страницы', 'Создать макеты', statuses['task_completed'], statuses['priority_high'], '2024-02-15', project_ids[1], e_ids[3]),
            ('Адаптивная верстка', 'Сверстать responsive', statuses['task_in_progress'], statuses['priority_high'], '2024-03-20', project_ids[1], e_ids[4]),
            ('Форма обратной связи', 'Реализовать форму', statuses['task_not_started'], statuses['priority_medium'], '2024-04-01', project_ids[1], e_ids[4]),
            ('Анализ процессов', 'Изучить процессы', statuses['task_in_progress'], statuses['priority_critical'], '2024-03-20', project_ids[2], e_ids[1]),
            ('Модуль закупок', 'Создать функционал закупок', statuses['task_not_started'], statuses['priority_high'], '2024-05-01', project_ids[2], e_ids[0]),
        ]

        task_ids = []
        for t in tasks:
            cursor.execute(
                'INSERT INTO tasks (task_name, description, status, priority, deadline, id_project, id_responsible) VALUES (%s, %s, %s, %s, %s, %s, %s) RETURNING id_task',
                t
            )
            task_ids.append(cursor.fetchone()[0])

        conn.commit()
        print(f"[OK] Добавлено {len(task_ids)} задач")

        # Добавляем историю
        print("\n[ADD] Добавление истории...")
        history = [
            (task_ids[0], statuses['task_not_started'], statuses['task_in_progress'], e_ids[1], 'Начата работа'),
            (task_ids[0], statuses['task_in_progress'], statuses['task_completed'], e_ids[1], 'Работа завершена'),
            (task_ids[1], statuses['task_not_started'], statuses['task_in_progress'], e_ids[0], 'Начата разработка'),
        ]

        for h in history:
            cursor.execute(
                'INSERT INTO task_history (id_task, previous_status, new_status, id_employee, comment) VALUES (%s, %s, %s, %s, %s)',
                h
            )

        conn.commit()
        print(f"[OK] Добавлено {len(history)} записей в историю")

        cursor.close()
        conn.close()

        print("\n" + "=" * 60)
        print("[OK] БАЗА ДАННЫХ УСПЕШНО ЗАПОЛНЕНА!")
        print("=" * 60)
        print(f"\nИтого:")
        print(f"  Клиентов: {len(c_ids)}")
        print(f"  Сотрудников: {len(e_ids)}")
        print(f"  Проектов: {len(project_ids)}")
        print(f"  Назначений: {len(assignments)}")
        print(f"  Задач: {len(task_ids)}")
        print(f"  Записей в истории: {len(history)}")
        print("=" * 60)

        return True

    except Exception as e:
        if conn:
            conn.rollback()
        print(f"\n[ERROR] Ошибка: {e}")
        import traceback
        traceback.print_exc()
        return False
    finally:
        if conn:
            conn.close()


if __name__ == '__main__':
    final_populate()
