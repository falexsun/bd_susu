# -*- coding: utf-8 -*-
"""
Скрипт для добавления проектов и задач (клиенты и сотрудники уже есть)
"""

from database import get_db_connection, get_enum_values

def get_status_values():
    """Получает правильные значения статусов из БД"""
    project_statuses = get_enum_values('project_status_enum', role='admin_user')
    task_statuses = get_enum_values('task_status_enum', role='admin_user')
    priorities = get_enum_values('priority_enum', role='admin_user')
    roles = get_enum_values('project_role_enum', role='admin_user')

    return {
        'active': project_statuses[0],
        'completed': project_statuses[1],
        'paused': project_statuses[2],
        'task_not_started': task_statuses[0],
        'task_in_progress': task_statuses[1],
        'task_review': task_statuses[2],
        'task_completed': task_statuses[3],
        'task_cancelled': task_statuses[4],
        'priority_low': priorities[0],
        'priority_medium': priorities[1],
        'priority_high': priorities[2],
        'priority_critical': priorities[3],
        'role_manager': roles[0],
        'role_developer': roles[1],
        'role_analyst': roles[2],
        'role_tester': roles[3],
        'role_designer': roles[4]
    }


def add_projects_and_tasks():
    """Добавляет проекты и задачи"""
    print("=" * 60)
    print("ДОБАВЛЕНИЕ ПРОЕКТОВ И ЗАДАЧ")
    print("=" * 60)

    statuses = get_status_values()

    conn = None
    try:
        conn = get_db_connection('admin_user')
        cursor = conn.cursor()

        # Проверяем наличие клиентов
        cursor.execute("SELECT COUNT(*) as count FROM clients")
        clients_count = cursor.fetchone()[0]
        print(f"\nНайдено клиентов: {clients_count}")

        cursor.execute("SELECT COUNT(*) as count FROM employees")
        employees_count = cursor.fetchone()[0]
        print(f"Найдено сотрудников: {employees_count}\n")

        if clients_count == 0 or employees_count == 0:
            print("[ERROR] Сначала нужно добавить клиентов и сотрудников!")
            return False

        # Очищаем проекты и задачи
        print("\n[DELETE] Очистка проектов и задач...")
        cursor.execute("DELETE FROM task_history;")
        cursor.execute("DELETE FROM tasks;")
        cursor.execute("DELETE FROM project_assignments;")
        cursor.execute("DELETE FROM projects;")
        conn.commit()
        print("[OK] Очистка завершена")

        # Добавляем проекты
        print("\n[ADD] Добавление проектов...")
        projects_data = [
            ('Разработка CRM системы', '2024-01-01', '2024-06-30', 500000.00, statuses['active'], 1),
            ('Модернизация корпоративного сайта', '2024-02-01', '2024-04-30', 200000.00, statuses['active'], 2),
            ('Внедрение ERP системы', '2024-03-01', '2024-12-31', 1000000.00, statuses['active'], 1),
            ('Мобильное приложение для клиентов', '2024-01-15', '2024-07-15', 350000.00, statuses['active'], 3),
            ('Система аналитики и отчетности', '2023-10-01', '2024-01-31', 450000.00, statuses['completed'], 4),
            ('Интернет-магазин', '2024-04-01', '2024-09-30', 600000.00, statuses['active'], 5),
            ('Система управления складом', '2023-08-01', '2023-12-15', 300000.00, statuses['completed'], 2)
        ]

        for i, project in enumerate(projects_data, 1):
            cursor.execute(
                '''INSERT INTO projects (project_name, start_date, end_date, budget, status, id_client)
                   VALUES (%s, %s, %s, %s, %s, %s)''',
                project
            )
            print(f"  [OK] Проект {i}/{len(projects_data)}: {project[0]}")

        conn.commit()
        print(f"\n[OK] Добавлено {len(projects_data)} проектов")

        # Добавляем назначения
        print("\n[ADD] Добавление назначений...")
        assignments_data = [
            (1, 1, statuses['role_developer'], '2024-01-01', None),
            (2, 1, statuses['role_analyst'], '2024-01-01', None),
            (3, 1, statuses['role_tester'], '2024-01-15', None),
            (6, 1, statuses['role_manager'], '2024-01-01', None),
            (4, 2, statuses['role_designer'], '2024-02-01', None),
            (5, 2, statuses['role_developer'], '2024-02-01', None),
            (3, 2, statuses['role_tester'], '2024-02-15', None),
            (1, 3, statuses['role_developer'], '2024-03-01', None),
            (2, 3, statuses['role_analyst'], '2024-03-01', None),
            (6, 3, statuses['role_manager'], '2024-03-01', None),
            (5, 4, statuses['role_developer'], '2024-01-15', None),
            (7, 4, statuses['role_developer'], '2024-01-15', None),
            (4, 4, statuses['role_designer'], '2024-01-15', None),
            (1, 5, statuses['role_developer'], '2023-10-01', '2024-01-31'),
            (2, 5, statuses['role_analyst'], '2023-10-01', '2024-01-31'),
            (5, 6, statuses['role_developer'], '2024-04-01', None),
            (4, 6, statuses['role_designer'], '2024-04-01', None),
            (3, 6, statuses['role_tester'], '2024-04-15', None)
        ]

        for assignment in assignments_data:
            cursor.execute(
                '''INSERT INTO project_assignments (id_employee, id_project, project_role, start_date, end_date)
                   VALUES (%s, %s, %s, %s, %s)''',
                assignment
            )

        conn.commit()
        print(f"[OK] Добавлено {len(assignments_data)} назначений")

        # Добавляем задачи
        print("\n[ADD] Добавление задач...")
        tasks_data = [
            ('Проектирование базы данных', 'Разработать структуру БД для CRM системы', statuses['task_completed'], statuses['priority_high'], '2024-01-15', 1, 2),
            ('Разработка API для работы с клиентами', 'Создать REST API endpoints', statuses['task_in_progress'], statuses['priority_high'], '2024-03-01', 1, 1),
            ('Создание интерфейса управления клиентами', 'Разработать UI для работы с клиентской базой', statuses['task_in_progress'], statuses['priority_medium'], '2024-03-15', 1, 1),
            ('Интеграция с email сервисом', 'Настроить отправку email уведомлений', statuses['task_not_started'], statuses['priority_medium'], '2024-04-01', 1, 1),
            ('Тестирование модуля аутентификации', 'Провести полное тестирование системы входа', statuses['task_review'], statuses['priority_high'], '2024-02-20', 1, 3),
            ('Дизайн главной страницы', 'Создать макеты главной страницы', statuses['task_completed'], statuses['priority_high'], '2024-02-15', 2, 4),
            ('Разработка адаптивной верстки', 'Сверстать responsive дизайн', statuses['task_in_progress'], statuses['priority_high'], '2024-03-20', 2, 5),
            ('Настройка формы обратной связи', 'Реализовать форму для связи с клиентами', statuses['task_not_started'], statuses['priority_medium'], '2024-04-01', 2, 5),
            ('Тестирование кроссбраузерности', 'Проверить работу во всех браузерах', statuses['task_not_started'], statuses['priority_medium'], '2024-04-15', 2, 3),
            ('Анализ бизнес-процессов', 'Изучить текущие бизнес-процессы компании', statuses['task_in_progress'], statuses['priority_critical'], '2024-03-20', 3, 2),
            ('Разработка модуля закупок', 'Создать функционал управления закупками', statuses['task_not_started'], statuses['priority_high'], '2024-05-01', 3, 1),
            ('Разработка модуля продаж', 'Создать функционал управления продажами', statuses['task_not_started'], statuses['priority_high'], '2024-06-01', 3, 1),
            ('Прототипирование экранов', 'Создать прототипы всех экранов приложения', statuses['task_completed'], statuses['priority_high'], '2024-02-01', 4, 4),
            ('Разработка экрана авторизации', 'Реализовать функционал входа и регистрации', statuses['task_in_progress'], statuses['priority_high'], '2024-03-15', 4, 5),
            ('Разработка каталога товаров', 'Создать экран со списком товаров', statuses['task_in_progress'], statuses['priority_medium'], '2024-04-01', 4, 7),
            ('Интеграция с платежной системой', 'Подключить оплату через приложение', statuses['task_not_started'], statuses['priority_critical'], '2024-05-15', 4, 5),
            ('Проектирование архитектуры', 'Разработать архитектуру интернет-магазина', statuses['task_in_progress'], statuses['priority_high'], '2024-04-20', 6, 5),
            ('Дизайн каталога товаров', 'Создать дизайн страницы каталога', statuses['task_not_started'], statuses['priority_high'], '2024-05-01', 6, 4),
            ('Разработка корзины покупок', 'Реализовать функционал корзины', statuses['task_not_started'], statuses['priority_high'], '2024-05-15', 6, 5),
            ('Настройка системы оплаты', 'Интегрировать платежные системы', statuses['task_not_started'], statuses['priority_critical'], '2024-06-01', 6, 5)
        ]

        for i, task in enumerate(tasks_data, 1):
            cursor.execute(
                '''INSERT INTO tasks (task_name, description, status, priority, deadline, id_project, id_responsible)
                   VALUES (%s, %s, %s, %s, %s, %s, %s)''',
                task
            )
            if i % 5 == 0:
                print(f"  [OK] Добавлено {i}/{len(tasks_data)} задач...")

        conn.commit()
        print(f"[OK] Всего добавлено {len(tasks_data)} задач")

        # Добавляем историю
        print("\n[ADD] Добавление истории изменений...")
        history_data = [
            (1, statuses['task_not_started'], statuses['task_in_progress'], 2, 'Начата работа над проектированием БД'),
            (1, statuses['task_in_progress'], statuses['task_completed'], 2, 'Структура БД утверждена и реализована'),
            (2, statuses['task_not_started'], statuses['task_in_progress'], 1, 'Начата разработка API'),
            (5, statuses['task_not_started'], statuses['task_in_progress'], 3, 'Начато тестирование'),
            (5, statuses['task_in_progress'], statuses['task_review'], 3, 'Тестирование завершено, отправлено на ревью'),
            (6, statuses['task_not_started'], statuses['task_in_progress'], 4, 'Начата работа над дизайном'),
            (6, statuses['task_in_progress'], statuses['task_completed'], 4, 'Дизайн утвержден заказчиком'),
            (13, statuses['task_not_started'], statuses['task_in_progress'], 4, 'Начато прототипирование'),
            (13, statuses['task_in_progress'], statuses['task_completed'], 4, 'Прототипы готовы и согласованы')
        ]

        for history in history_data:
            cursor.execute(
                '''INSERT INTO task_history (id_task, previous_status, new_status, id_employee, comment)
                   VALUES (%s, %s, %s, %s, %s)''',
                history
            )

        conn.commit()
        print(f"[OK] Добавлено {len(history_data)} записей в историю")

        cursor.close()
        conn.close()

        print("\n" + "=" * 60)
        print("[OK] ПРОЕКТЫ И ЗАДАЧИ УСПЕШНО ДОБАВЛЕНЫ!")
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
    add_projects_and_tasks()
