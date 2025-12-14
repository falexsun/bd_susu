# -*- coding: utf-8 -*-
"""
Скрипт для заполнения базы данных тестовыми данными
Версия 2 - использует явные unicode строки
"""

from database import get_db_connection, get_enum_values
from config import Config
import psycopg2

def get_status_values():
    """Получает правильные значения статусов из БД"""
    project_statuses = get_enum_values('project_status_enum', role='admin_user')
    task_statuses = get_enum_values('task_status_enum', role='admin_user')
    priorities = get_enum_values('priority_enum', role='admin_user')
    roles = get_enum_values('project_role_enum', role='admin_user')

    return {
        'active': project_statuses[0],  # Активный
        'completed': project_statuses[1],  # Завершенный
        'paused': project_statuses[2],  # Приостановленный
        'task_not_started': task_statuses[0],  # Не начата
        'task_in_progress': task_statuses[1],  # В работе
        'task_review': task_statuses[2],  # На проверке
        'task_completed': task_statuses[3],  # Завершена
        'task_cancelled': task_statuses[4],  # Отменена
        'priority_low': priorities[0],  # Низкий
        'priority_medium': priorities[1],  # Средний
        'priority_high': priorities[2],  # Высокий
        'priority_critical': priorities[3],  # Критический
        'role_manager': roles[0],  # Менеджер
        'role_developer': roles[1],  # Разработчик
        'role_analyst': roles[2],  # Аналитик
        'role_tester': roles[3],  # Тестировщик
        'role_designer': roles[4]  # Дизайнер
    }


def clear_all_data():
    """Очищает все данные из таблиц"""
    print("\n[DELETE] Очистка существующих данных...")

    conn = None
    try:
        conn = get_db_connection('admin_user')
        cursor = conn.cursor()

        # Очищаем таблицы в правильном порядке
        tables = [
            'task_history',
            'tasks',
            'project_assignments',
            'projects',
            'employees',
            'clients'
        ]

        for table in tables:
            cursor.execute(f"DELETE FROM {table};")
            print(f"  [OK] Таблица {table} очищена")

        # Сбрасываем счетчики последовательностей
        sequences = [
            'clients_id_client_seq',
            'employees_id_employee_seq',
            'projects_id_project_seq',
            'project_assignments_id_assignment_seq',
            'tasks_id_task_seq',
            'task_history_id_history_seq'
        ]

        for seq in sequences:
            try:
                cursor.execute(f"ALTER SEQUENCE {seq} RESTART WITH 1;")
            except:
                pass

        conn.commit()
        cursor.close()
        conn.close()

        print("[OK] Все данные успешно удалены!\n")
        return True

    except Exception as e:
        if conn:
            conn.rollback()
        print(f"[ERROR] Ошибка при очистке данных: {e}\n")
        return False
    finally:
        if conn:
            conn.close()


def populate_data():
    """Заполняет базу данных тестовыми данными"""
    print("=" * 60)
    print("ЗАПОЛНЕНИЕ БАЗЫ ДАННЫХ ТЕСТОВЫМИ ДАННЫМИ")
    print("=" * 60)

    # Получаем правильные значения статусов из БД
    statuses = get_status_values()

    conn = None
    try:
        conn = get_db_connection('admin_user')
        cursor = conn.cursor()

        # 1. КЛИЕНТЫ
        print("\n[ADD] Добавление клиентов...")
        clients_data = [
            ('ООО "ТехноСтрой"', 'Петров Петр Петрович', 'petrov@technostroy.ru', '+79001234567'),
            ('АО "ИнфоСистемы"', 'Сидорова Анна Ивановна', 'sidorova@infosys.ru', '+79007654321'),
            ('ИП Иванов', 'Иванов Иван Иванович', 'ivanov@business.ru', '+79009876543'),
            ('ООО "ЦифроТех"', 'Кузнецова Мария Сергеевна', 'kuznetsova@cifrotech.ru', '+79005551234'),
            ('ЗАО "БизнесПро"', 'Смирнов Андрей Викторович', 'smirnov@bizpro.ru', '+79005559876')
        ]

        for i, client in enumerate(clients_data, 1):
            try:
                cursor.execute(
                    '''INSERT INTO clients (company_name, contact_person, email, phone)
                       VALUES (%s, %s, %s, %s)''',
                    client
                )
                conn.commit()  # Сохраняем сразу
                print(f"  [OK] Клиент {i}/{len(clients_data)}: {client[0]}")
            except Exception as e:
                print(f"  [ERROR] Ошибка при добавлении клиента {client[0]}: {e}")
        print(f"  [OK] Завершено добавление клиентов")

        # 2. СОТРУДНИКИ
        print("\n[ADD] Добавление сотрудников...")
        employees_data = [
            ('Смирнов Алексей Владимирович', 'Senior разработчик', 'smirnov@company.com', '+79001111111', '2022-01-15'),
            ('Козлова Ольга Сергеевна', 'Бизнес-аналитик', 'kozlova@company.com', '+79002222222', '2022-02-20'),
            ('Морозов Дмитрий Петрович', 'QA инженер', 'morozov@company.com', '+79003333333', '2022-03-10'),
            ('Новикова Елена Игоревна', 'UI/UX дизайнер', 'novikova@company.com', '+79004444444', '2022-04-05'),
            ('Волков Сергей Александрович', 'Middle разработчик', 'volkov@company.com', '+79005555555', '2022-05-12'),
            ('Павлова Татьяна Николаевна', 'Project Manager', 'pavlova@company.com', '+79006666666', '2022-06-18'),
            ('Соколов Михаил Игоревич', 'Junior разработчик', 'sokolov@company.com', '+79007777777', '2023-01-20'),
            ('Лебедева Анастасия Дмитриевна', 'Технический писатель', 'lebedeva@company.com', '+79008888888', '2023-02-15')
        ]

        for employee in employees_data:
            cursor.execute(
                '''INSERT INTO employees (full_name, position, email, phone, hire_date)
                   VALUES (%s, %s, %s, %s, %s)''',
                employee
            )
        conn.commit()  # Сохраняем сразу
        print(f"  [OK] Добавлено {len(employees_data)} сотрудников")

        # 3. ПРОЕКТЫ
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
            try:
                print(f"    Добавление проекта {i}/{len(projects_data)}: {project[0]}, id_client={project[5]}")
                cursor.execute(
                    '''INSERT INTO projects (project_name, start_date, end_date, budget, status, id_client)
                       VALUES (%s, %s, %s, %s, %s, %s)''',
                    project
                )
                conn.commit()
                print(f"  [OK] Проект {i}/{len(projects_data)}: {project[0]}")
            except Exception as e:
                print(f"  [ERROR] Ошибка при добавлении проекта {project[0]}: {e}")
                conn.rollback()
        print(f"  [OK] Завершено добавление проектов")

        # 4. НАЗНАЧЕНИЯ НА ПРОЕКТЫ
        print("\n[ADD] Добавление назначений на проекты...")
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
        print(f"  [OK] Добавлено {len(assignments_data)} назначений")

        # 5. ЗАДАЧИ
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

        for task in tasks_data:
            cursor.execute(
                '''INSERT INTO tasks (task_name, description, status, priority, deadline, id_project, id_responsible)
                   VALUES (%s, %s, %s, %s, %s, %s, %s)''',
                task
            )
        print(f"  [OK] Добавлено {len(tasks_data)} задач")

        # 6. ИСТОРИЯ ИЗМЕНЕНИЙ
        print("\n[ADD] Добавление истории изменений задач...")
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
        print(f"  [OK] Добавлено {len(history_data)} записей в историю")

        # Сохраняем изменения
        conn.commit()
        cursor.close()
        conn.close()

        print("\n" + "=" * 60)
        print("[OK] БАЗА ДАННЫХ УСПЕШНО ЗАПОЛНЕНА ТЕСТОВЫМИ ДАННЫМИ!")
        print("=" * 60)
        print("\nИтого добавлено:")
        print(f"  Клиентов: {len(clients_data)}")
        print(f"  Сотрудников: {len(employees_data)}")
        print(f"  Проектов: {len(projects_data)}")
        print(f"  Назначений: {len(assignments_data)}")
        print(f"  Задач: {len(tasks_data)}")
        print(f"  Записей в истории: {len(history_data)}")
        print("=" * 60)

        return True

    except Exception as e:
        if conn:
            conn.rollback()
        print(f"\n[ERROR] Ошибка при заполнении данных: {e}")
        import traceback
        traceback.print_exc()
        print("=" * 60)
        return False
    finally:
        if conn:
            conn.close()


if __name__ == '__main__':
    # Сначала очищаем данные
    if clear_all_data():
        # Затем заполняем новыми
        populate_data()
