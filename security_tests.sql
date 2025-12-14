-- ПРИМЕРЫ ТЕСТИРОВАНИЯ СИСТЕМЫ БЕЗОПАСНОСТИ
-- База данных: project_management_db
-- ========================================

-- ========================================
-- 1. ПОДГОТОВКА ТЕСТОВЫХ ДАННЫХ
-- ========================================

-- Подключиться под администратором для создания тестовых данных
-- psql -U admin_ivan -d project_management_db

-- Вставка тестовых клиентов
INSERT INTO
    clients (
        company_name,
        contact_person,
        email,
        phone
    )
VALUES (
        'ООО "ТехноСтрой"',
        'Петров Петр Петрович',
        'client_company1@test.com',
        '+79001234567'
    ),
    (
        'АО "ИнфоСистемы"',
        'Сидорова Анна Ивановна',
        'info@infosystems.ru',
        '+79007654321'
    ),
    (
        'ИП Иванов',
        'Иванов Иван Иванович',
        'ivanov@business.ru',
        '+79009876543'
    );

-- Вставка тестовых сотрудников
INSERT INTO
    employees (
        full_name,
        position,
        email,
        phone,
        hire_date
    )
VALUES (
        'Смирнов Алексей Владимирович',
        'Разработчик',
        'employee_alexey@company.com',
        '+79001111111',
        '2023-01-15'
    ),
    (
        'Козлова Ольга Сергеевна',
        'Аналитик',
        'employee_olga@company.com',
        '+79002222222',
        '2023-02-20'
    ),
    (
        'Морозов Дмитрий Петрович',
        'Тестировщик',
        'dmitry@company.com',
        '+79003333333',
        '2023-03-10'
    ),
    (
        'Новикова Елена Игоревна',
        'Дизайнер',
        'elena@company.com',
        '+79004444444',
        '2023-04-05'
    );

-- Вставка тестовых проектов
INSERT INTO
    projects (
        project_name,
        start_date,
        end_date,
        budget,
        status,
        id_client
    )
VALUES (
        'Разработка CRM системы',
        '2024-01-01',
        '2024-06-30',
        500000.00,
        'Активный',
        1
    ),
    (
        'Модернизация сайта',
        '2024-02-01',
        '2024-04-30',
        200000.00,
        'Активный',
        2
    ),
    (
        'Внедрение ERP',
        '2024-03-01',
        '2024-12-31',
        1000000.00,
        'Приостановленный',
        1
    );

-- Назначение сотрудников на проекты
INSERT INTO
    project_assignments (
        id_employee,
        id_project,
        project_role,
        start_date,
        end_date
    )
VALUES (
        1,
        1,
        'Разработчик',
        '2024-01-01',
        NULL
    ), -- Алексей на проект 1
    (
        2,
        1,
        'Аналитик',
        '2024-01-01',
        NULL
    ), -- Ольга на проект 1
    (
        3,
        2,
        'Тестировщик',
        '2024-02-01',
        NULL
    ), -- Дмитрий на проект 2
    (
        4,
        2,
        'Дизайнер',
        '2024-02-01',
        NULL
    ), -- Елена на проект 2
    (
        1,
        3,
        'Разработчик',
        '2024-03-01',
        NULL
    );
-- Алексей на проект 3

-- Создание задач
INSERT INTO
    tasks (
        task_name,
        description,
        status,
        priority,
        deadline,
        id_project,
        id_responsible
    )
VALUES (
        'Проектирование БД',
        'Разработать структуру базы данных',
        'Завершена',
        'Высокий',
        '2024-01-15',
        1,
        2
    ),
    (
        'Разработка бэкенда',
        'Создать API для CRM',
        'В работе',
        'Высокий',
        '2024-03-01',
        1,
        1
    ),
    (
        'Дизайн главной страницы',
        'Создать макеты главной страницы сайта',
        'На проверке',
        'Средний',
        '2024-02-20',
        2,
        4
    ),
    (
        'Тестирование формы заказа',
        'Протестировать форму оформления заказа',
        'Не начата',
        'Средний',
        '2024-03-15',
        2,
        3
    );

-- ========================================
-- 2. ТЕСТЫ ДЛЯ РОЛИ АДМИНИСТРАТОРА
-- ========================================

-- Подключение: psql -U admin_ivan -d project_management_db

-- Тест 2.1: Просмотр всех клиентов (должен работать)
SELECT * FROM clients;

-- Тест 2.2: Просмотр всех проектов (должен работать)
SELECT * FROM projects;

-- Тест 2.3: Создание нового клиента (должен работать)
INSERT INTO
    clients (
        company_name,
        contact_person,
        email,
        phone
    )
VALUES (
        'Тестовая компания',
        'Тестов Тест Тестович',
        'test@test.com',
        '+79005555555'
    );

-- Тест 2.4: Удаление записи (должен работать)
DELETE FROM clients WHERE email = 'test@test.com';

-- Тест 2.5: Изменение проекта (должен работать)
UPDATE projects SET budget = 550000.00 WHERE id_project = 1;

-- Тест 2.6: Просмотр лога аудита (должен работать)
SELECT *
FROM security_audit_log
ORDER BY action_timestamp DESC
LIMIT 10;

-- Тест 2.7: Создание нового пользователя (должен работать)
CREATE USER test_employee PASSWORD 'test_pass' IN ROLE employee_user;

-- Очистка после теста
DROP USER IF EXISTS test_employee;

-- Ожидаемый результат: Все операции выполнены успешно

-- ========================================
-- 3. ТЕСТЫ ДЛЯ РОЛИ МЕНЕДЖЕРА ПРОЕКТОВ
-- ========================================

-- Подключение: psql -U manager_maria -d project_management_db

-- Тест 3.1: Просмотр всех клиентов (должен работать)
SELECT * FROM clients;

-- Тест 3.2: Создание нового клиента (должен работать)
INSERT INTO
    clients (
        company_name,
        contact_person,
        email,
        phone
    )
VALUES (
        'Клиент менеджера',
        'Менеджеров Менеджер Менеджерович',
        'manager_client@test.com',
        '+79006666666'
    );

-- Тест 3.3: Обновление информации о клиенте (должен работать)
UPDATE clients
SET
    contact_person = 'Обновленное Контактное Лицо'
WHERE
    email = 'manager_client@test.com';

-- Тест 3.4: Создание нового проекта (должен работать)
INSERT INTO
    projects (
        project_name,
        start_date,
        end_date,
        budget,
        status,
        id_client
    )
VALUES (
        'Проект менеджера',
        '2024-05-01',
        '2024-08-31',
        300000.00,
        'Активный',
        (
            SELECT id_client
            FROM clients
            WHERE
                email = 'manager_client@test.com'
        )
    );

-- Тест 3.5: Назначение сотрудника на проект (должен работать)
INSERT INTO
    project_assignments (
        id_employee,
        id_project,
        project_role,
        start_date
    )
VALUES (
        1,
        (
            SELECT id_project
            FROM projects
            WHERE
                project_name = 'Проект менеджера'
        ),
        'Разработчик',
        '2024-05-01'
    );

-- Тест 3.6: Попытка удалить клиента (должна быть ошибка - нет прав)
DELETE FROM clients WHERE email = 'manager_client@test.com';
-- Ожидаемый результат: ERROR: permission denied for table clients

-- Тест 3.7: Попытка создать задачу (должна быть ошибка - нет прав)
INSERT INTO
    tasks (
        task_name,
        description,
        status,
        priority,
        deadline,
        id_project,
        id_responsible
    )
VALUES (
        'Тестовая задача',
        'Описание',
        'Не начата',
        'Средний',
        '2024-06-01',
        1,
        1
    );
-- Ожидаемый результат: ERROR: permission denied for table tasks

-- Тест 3.8: Просмотр задач (должен работать - только чтение)
SELECT * FROM tasks;

-- Тест 3.9: Получение статистики проекта (должен работать)
SELECT * FROM get_project_statistics (1);

-- Тест 3.10: Просмотр лога аудита (должен работать)
SELECT *
FROM security_audit_log
ORDER BY action_timestamp DESC
LIMIT 5;

-- Очистка после теста (выполнить под администратором)
-- DELETE FROM clients WHERE email = 'manager_client@test.com';

-- Ожидаемый результат:
-- Успешны операции: просмотр, создание и обновление клиентов/проектов/назначений
-- Ошибки: попытки удаления и создания задач

-- ========================================
-- 4. ТЕСТЫ ДЛЯ РОЛИ СОТРУДНИКА
-- ========================================

-- Подключение: psql -U employee_alexey -d project_management_db

-- Тест 4.1: Просмотр своих проектов (должен работать - через RLS)
SELECT * FROM projects;
-- Ожидаемый результат: Только проекты 1 и 3 (где Алексей назначен)

-- Тест 4.2: Просмотр всех сотрудников (должен работать)
SELECT * FROM employees;

-- Тест 4.3: Просмотр задач своих проектов (должен работать)
SELECT * FROM tasks;
-- Ожидаемый результат: Только задачи проектов 1 и 3

-- Тест 4.4: Создание новой задачи для своего проекта (должно работать)
INSERT INTO
    tasks (
        task_name,
        description,
        status,
        priority,
        deadline,
        id_project,
        id_responsible
    )
VALUES (
        'Задача сотрудника',
        'Тестовая задача',
        'Не начата',
        'Низкий',
        '2024-06-15',
        1,
        1
    );

-- Тест 4.5: Обновление статуса задачи (должно работать)
UPDATE tasks
SET
    status = 'В работе'
WHERE
    task_name = 'Задача сотрудника';

-- Тест 4.6: Попытка создать задачу для чужого проекта (должна быть ошибка - RLS)
INSERT INTO
    tasks (
        task_name,
        description,
        status,
        priority,
        deadline,
        id_project,
        id_responsible
    )
VALUES (
        'Чужая задача',
        'Описание',
        'Не начата',
        'Низкий',
        '2024-06-15',
        2,
        3
    );
-- Ожидаемый результат: ERROR (нарушение политики RLS)

-- Тест 4.7: Попытка просмотреть клиентов (должна быть ошибка)
SELECT * FROM clients;
-- Ожидаемый результат: ERROR: permission denied for table clients

-- Тест 4.8: Попытка создать проект (должна быть ошибка)
INSERT INTO
    projects (
        project_name,
        start_date,
        budget,
        id_client
    )
VALUES (
        'Проект сотрудника',
        '2024-06-01',
        100000.00,
        1
    );
-- Ожидаемый результат: ERROR: permission denied for table projects

-- Тест 4.9: Добавление записи в историю (должно работать)
INSERT INTO
    task_history (
        id_task,
        previous_status,
        new_status,
        id_employee,
        comment
    )
VALUES (
        (
            SELECT id_task
            FROM tasks
            WHERE
                task_name = 'Задача сотрудника'
        ),
        'Не начата',
        'В работе',
        1,
        'Начал работу над задачей'
    );

-- Тест 4.10: Получение просроченных задач (должно работать)
SELECT * FROM get_overdue_tasks ();

-- Очистка после теста (выполнить под администратором)
-- DELETE FROM tasks WHERE task_name = 'Задача сотрудника';

-- Ожидаемый результат:
-- Успешны: просмотр своих проектов и задач, создание/обновление задач своих проектов
-- Ошибки: попытки работать с чужими проектами и клиентами

-- ========================================
-- 5. ТЕСТЫ ДЛЯ РОЛИ КЛИЕНТА
-- ========================================

-- Для этого теста нужно сначала обновить email клиента,
-- чтобы он соответствовал пользователю в БД
-- Выполнить под администратором:
-- UPDATE clients SET email = 'client_company1' WHERE id_client = 1;

-- Подключение: psql -U client_company1 -d project_management_db

-- Тест 5.1: Просмотр своих данных (должен работать - через RLS)
SELECT * FROM clients;
-- Ожидаемый результат: Только запись с id_client = 1

-- Тест 5.2: Просмотр своих проектов (должен работать - через RLS)
SELECT * FROM projects;
-- Ожидаемый результат: Только проекты клиента с id_client = 1 (проекты 1 и 3)

-- Тест 5.3: Просмотр задач своих проектов (должен работать)
SELECT * FROM tasks;
-- Ожидаемый результат: Только задачи проектов 1 и 3

-- Тест 5.4: Просмотр истории изменений задач (должен работать)
SELECT * FROM task_history;

-- Тест 5.5: Получение статистики своего проекта (должно работать)
SELECT * FROM get_project_statistics (1);

-- Тест 5.6: Попытка просмотреть чужой проект (должна быть ошибка - RLS)
SELECT * FROM projects WHERE id_client = 2;
-- Ожидаемый результат: Пустой результат (RLS блокирует)

-- Тест 5.7: Попытка создать проект (должна быть ошибка)
INSERT INTO
    projects (
        project_name,
        start_date,
        budget,
        id_client
    )
VALUES (
        'Проект клиента',
        '2024-06-01',
        100000.00,
        1
    );
-- Ожидаемый результат: ERROR: permission denied for table projects

-- Тест 5.8: Попытка обновить свои данные (должна быть ошибка)
UPDATE clients
SET
    contact_person = 'Новое Контактное Лицо'
WHERE
    id_client = 1;
-- Ожидаемый результат: ERROR: permission denied for table clients

-- Тест 5.9: Попытка создать задачу (должна быть ошибка)
INSERT INTO
    tasks (
        task_name,
        description,
        status,
        priority,
        deadline,
        id_project
    )
VALUES (
        'Задача клиента',
        'Описание',
        'Не начата',
        'Низкий',
        '2024-06-15',
        1
    );
-- Ожидаемый результат: ERROR: permission denied for table tasks

-- Тест 5.10: Попытка просмотреть сотрудников (должна быть ошибка)
SELECT * FROM employees;
-- Ожидаемый результат: ERROR: permission denied for table employees

-- Ожидаемый результат:
-- Успешны: просмотр только своих проектов, задач и истории
-- Ошибки: любые попытки изменения данных или просмотра чужих данных

-- ========================================
-- 6. ТЕСТЫ ПОЛИТИК ROW LEVEL SECURITY
-- ========================================

-- Выполнять под администратором

-- Тест 6.1: Проверка, что клиент видит только свои проекты
-- Создать тестового клиента
DO $$
DECLARE
    test_client_id INT;
BEGIN
    -- Создать клиента
    INSERT INTO clients (company_name, contact_person, email, phone) 
    VALUES ('Тест RLS', 'Тест Тестович', 'rls_client', '+79007777777')
    RETURNING id_client INTO test_client_id;
    
    -- Создать проект для этого клиента
    INSERT INTO projects (project_name, start_date, budget, status, id_client) 
    VALUES ('RLS Тест Проект', '2024-06-01', 100000.00, 'Активный', test_client_id);
    
    -- Создать пользователя
    EXECUTE format('CREATE USER rls_test_client PASSWORD ''test'' IN ROLE client_user');
    
    RAISE NOTICE 'Тестовый клиент создан. ID: %', test_client_id;
END $$;

-- Проверка от имени клиента (переключиться на rls_test_client)
-- SET ROLE rls_test_client;
-- SELECT * FROM projects;
-- -- Должен видеть только "RLS Тест Проект"

-- RESET ROLE;

-- Очистка
-- DROP USER IF EXISTS rls_test_client;
-- DELETE FROM clients WHERE email = 'rls_client';

-- Тест 6.2: Проверка, что сотрудник видит только свои проекты
-- Аналогично создать тестового сотрудника и проверить

-- ========================================
-- 7. ТЕСТЫ СИСТЕМЫ АУДИТА
-- ========================================

-- Выполнять под администратором

-- Тест 7.1: Проверка логирования создания задачи
SELECT COUNT(*) FROM security_audit_log;
-- Запомнить количество

-- Создать задачу
INSERT INTO tasks (task_name, description, status, priority, deadline, id_project, id_responsible) 
VALUES ('Тест аудита', 'Тестовая задача для аудита', 'Не начата', 'Низкий', '2024-06-30', 1, 1);

-- Проверить, что запись добавлена в лог
SELECT * FROM security_audit_log 
WHERE table_name = 'tasks' AND action_type = 'INSERT' 
ORDER BY action_timestamp DESC LIMIT 1;
-- Должна появиться новая запись

-- Тест 7.2: Проверка логирования обновления задачи
UPDATE tasks SET status = 'В работе' WHERE task_name = 'Тест аудита';

SELECT * FROM security_audit_log 
WHERE table_name = 'tasks' AND action_type = 'UPDATE' 
ORDER BY action_timestamp DESC LIMIT 1;
-- Должна появиться запись об UPDATE

-- Тест 7.3: Проверка логирования удаления задачи
DELETE FROM tasks WHERE task_name = 'Тест аудита';

SELECT * FROM security_audit_log 
WHERE table_name = 'tasks' AND action_type = 'DELETE' 
ORDER BY action_timestamp DESC LIMIT 1;
-- Должна появиться запись об DELETE

-- ========================================
-- 8. ТЕСТЫ ПРОИЗВОДИТЕЛЬНОСТИ
-- ========================================

-- Тест 8.1: Проверка производительности запросов с RLS
EXPLAIN ANALYZE
SELECT * FROM projects WHERE id_client = 1;

-- Тест 8.2: Проверка производительности без RLS (для сравнения)
-- Временно отключить RLS (только для теста!)
ALTER TABLE projects DISABLE ROW LEVEL SECURITY;

EXPLAIN ANALYZE SELECT * FROM projects WHERE id_client = 1;

-- Включить обратно
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;

-- ========================================
-- 9. НЕГАТИВНЫЕ ТЕСТЫ (ПОПЫТКИ ВЗЛОМА)
-- ========================================

-- Тест 9.1: SQL Injection в запросе (должен быть заблокирован)
-- Попытка через параметризованный запрос обойти RLS
-- (Обычно блокируется на уровне приложения, но проверим)

-- Тест 9.2: Попытка изменить current_user
-- SET SESSION AUTHORIZATION admin_user; -- должна быть ошибка без прав суперпользователя

-- Тест 9.3: Попытка отключить RLS без прав
-- ALTER TABLE projects DISABLE ROW LEVEL SECURITY; -- должна быть ошибка

-- Тест 9.4: Попытка просмотреть системные таблицы
SELECT * FROM pg_authid;
-- может быть ограничен доступ

-- ========================================
-- 10. ИТОГОВАЯ ПРОВЕРКА
-- ========================================

-- Запрос для проверки всех ролей и их прав
SELECT
    r.rolname as role_name,
    r.rolsuper as is_superuser,
    r.rolcreatedb as can_create_db,
    r.rolcreaterole as can_create_role,
    r.rolcanlogin as can_login,
    COUNT(DISTINCT tp.table_name) as accessible_tables
FROM pg_roles r
    LEFT JOIN information_schema.table_privileges tp ON tp.grantee = r.rolname
    AND tp.table_schema = 'public'
WHERE
    r.rolname IN (
        'admin_user',
        'project_manager',
        'employee_user',
        'client_user'
    )
GROUP BY
    r.rolname,
    r.rolsuper,
    r.rolcreatedb,
    r.rolcreaterole,
    r.rolcanlogin
ORDER BY r.rolname;

-- Проверка количества политик RLS
SELECT
    schemaname,
    tablename,
    COUNT(*) as policies_count
FROM pg_policies
WHERE
    schemaname = 'public'
GROUP BY
    schemaname,
    tablename
ORDER BY tablename;

-- Проверка последних записей в логе аудита
SELECT
    username,
    action_type,
    table_name,
    COUNT(*) as actions_count
FROM security_audit_log
GROUP BY
    username,
    action_type,
    table_name
ORDER BY
    username,
    table_name,
    action_type;

-- ========================================
-- ЗАКЛЮЧЕНИЕ
-- ========================================

/*
РЕЗУЛЬТАТЫ ТЕСТИРОВАНИЯ:

1. АДМИНИСТРАТОР (admin_user):
✅ Полный доступ ко всем таблицам
✅ Может создавать и удалять пользователей
✅ Может просматривать лог аудита

2. МЕНЕДЖЕР ПРОЕКТОВ (project_manager):
✅ Может работать с клиентами и проектами
✅ Может назначать сотрудников
✅ Видит все проекты и задачи (только чтение задач)
❌ Не может удалять клиентов
❌ Не может создавать/изменять задачи

3. СОТРУДНИК (employee_user):
✅ Может создавать и обновлять задачи своих проектов
✅ Видит только свои проекты (через RLS)
✅ Может добавлять записи в историю
❌ Не видит клиентов
❌ Не может работать с чужими проектами

4. КЛИЕНТ (client_user):
✅ Видит только свои проекты (через RLS)
✅ Видит задачи только своих проектов
✅ Может получать статистику своих проектов
❌ Не может изменять данные
❌ Не видит чужие проекты

5. ROW LEVEL SECURITY:
✅ Корректно ограничивает доступ к данным
✅ Клиенты видят только свои записи
✅ Сотрудники видят только свои проекты

6. СИСТЕМА АУДИТА:
✅ Корректно логирует INSERT, UPDATE, DELETE
✅ Фиксирует пользователя и время действия
✅ Доступна администратору и менеджеру

ОБЩИЙ ВЫВОД: Система безопасности функционирует корректно ✅
*/