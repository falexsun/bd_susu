-- ========================================
-- НАСТРОЙКА БЕЗОПАСНОСТИ БД
-- Система управления проектами
-- ========================================

-- Database: project_management_db

/* 
РОЛИ ПОЛЬЗОВАТЕЛЕЙ:
1. Менеджер проектов (project_manager) - М
   - Регистрация клиентов и проектов
   - Назначение сотрудников на проекты
   
2. Сотрудник (employee_user) - С
   - Создание и отслеживание задач
   
3. Клиент (client_user) - К
   - Просмотр статуса проектов
   
4. Администратор (admin_user) - А
   - Полное администрирование системы
*/

-- ========================================
-- 1. СОЗДАНИЕ РОЛЕЙ
-- ========================================

-- Создание роли: Администратор
CREATE ROLE admin_user WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    CONNECTION LIMIT -1;

-- Создание роли: Менеджер проектов
CREATE ROLE project_manager WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    CONNECTION LIMIT -1;

-- Создание роли: Сотрудник
CREATE ROLE employee_user WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    CONNECTION LIMIT -1;

-- Создание роли: Клиент
CREATE ROLE client_user WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    CONNECTION LIMIT -1;

-- Комментарии к ролям
COMMENT ON ROLE admin_user IS 'Администратор системы - полный доступ ко всем данным';
COMMENT ON ROLE project_manager IS 'Менеджер проектов - управление клиентами, проектами и назначениями';
COMMENT ON ROLE employee_user IS 'Сотрудник - работа с задачами';
COMMENT ON ROLE client_user IS 'Клиент - просмотр информации о проектах';

-- ========================================
-- 2. НАЗНАЧЕНИЕ ПРАВ РОЛЯМ
-- ========================================

-- ----------------------------------------
-- 2.1. АДМИНИСТРАТОР (admin_user)
-- Полный доступ ко всем таблицам и объектам
-- ----------------------------------------

-- Полные права на все таблицы
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_user;

-- Права на последовательности (для автоинкремента)
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_user;

-- Права на выполнение всех функций
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO admin_user;

-- Права на типы данных
GRANT USAGE ON TYPE project_status_enum TO admin_user;
GRANT USAGE ON TYPE task_status_enum TO admin_user;
GRANT USAGE ON TYPE priority_enum TO admin_user;
GRANT USAGE ON TYPE project_role_enum TO admin_user;

-- Права на схему
GRANT USAGE ON SCHEMA public TO admin_user;

-- ----------------------------------------
-- 2.2. МЕНЕДЖЕР ПРОЕКТОВ (project_manager)
-- Регистрация клиентов и проектов
-- Назначение сотрудников на проекты
-- ----------------------------------------

-- Права на таблицу Клиенты
GRANT SELECT, INSERT, UPDATE ON clients TO project_manager;
GRANT USAGE, SELECT ON SEQUENCE clients_id_client_seq TO project_manager;

-- Права на таблицу Проекты
GRANT SELECT, INSERT, UPDATE ON projects TO project_manager;
GRANT USAGE, SELECT ON SEQUENCE projects_id_project_seq TO project_manager;

-- Права на таблицу Назначения на проекты
GRANT SELECT, INSERT, UPDATE, DELETE ON project_assignments TO project_manager;
GRANT USAGE, SELECT ON SEQUENCE project_assignments_id_assignment_seq TO project_manager;

-- Права на таблицу Сотрудники (только чтение для назначений)
GRANT SELECT ON employees TO project_manager;

-- Права на таблицу Задачи (только чтение для мониторинга)
GRANT SELECT ON tasks TO project_manager;

-- Права на таблицу История изменений (только чтение)
GRANT SELECT ON task_history TO project_manager;

-- Права на типы данных
GRANT USAGE ON TYPE project_status_enum TO project_manager;
GRANT USAGE ON TYPE task_status_enum TO project_manager;
GRANT USAGE ON TYPE priority_enum TO project_manager;
GRANT USAGE ON TYPE project_role_enum TO project_manager;

-- Права на функции
GRANT EXECUTE ON FUNCTION get_project_statistics(INT) TO project_manager;
GRANT EXECUTE ON FUNCTION get_overdue_tasks(INT) TO project_manager;

-- Права на схему
GRANT USAGE ON SCHEMA public TO project_manager;

-- ----------------------------------------
-- 2.3. СОТРУДНИК (employee_user)
-- Создание и отслеживание задач
-- ----------------------------------------

-- Права на таблицу Задачи
GRANT SELECT, INSERT, UPDATE ON tasks TO employee_user;
GRANT USAGE, SELECT ON SEQUENCE tasks_id_task_seq TO employee_user;

-- Права на таблицу История изменений
GRANT SELECT, INSERT ON task_history TO employee_user;
GRANT USAGE, SELECT ON SEQUENCE task_history_id_history_seq TO employee_user;

-- Права на таблицу Проекты (только чтение для связи с задачами)
GRANT SELECT ON projects TO employee_user;

-- Права на таблицу Сотрудники (только чтение)
GRANT SELECT ON employees TO employee_user;

-- Права на типы данных
GRANT USAGE ON TYPE task_status_enum TO employee_user;
GRANT USAGE ON TYPE priority_enum TO employee_user;
GRANT USAGE ON TYPE project_status_enum TO employee_user;

-- Права на функции
GRANT EXECUTE ON FUNCTION get_project_statistics(INT) TO employee_user;
GRANT EXECUTE ON FUNCTION get_overdue_tasks(INT) TO employee_user;

-- Права на схему
GRANT USAGE ON SCHEMA public TO employee_user;

-- ----------------------------------------
-- 2.4. КЛИЕНТ (client_user)
-- Просмотр статуса проектов
-- ----------------------------------------

-- Права на таблицу Проекты (только чтение)
GRANT SELECT ON projects TO client_user;

-- Права на таблицу Задачи (только чтение)
GRANT SELECT ON tasks TO client_user;

-- Права на таблицу История изменений (только чтение)
GRANT SELECT ON task_history TO client_user;

-- Права на таблицу Клиенты (только чтение своих данных)
GRANT SELECT ON clients TO client_user;

-- Права на типы данных
GRANT USAGE ON TYPE project_status_enum TO client_user;
GRANT USAGE ON TYPE task_status_enum TO client_user;
GRANT USAGE ON TYPE priority_enum TO client_user;

-- Права на функции (для просмотра статистики)
GRANT EXECUTE ON FUNCTION get_project_statistics(INT) TO client_user;
GRANT EXECUTE ON FUNCTION get_overdue_tasks(INT) TO client_user;

-- Права на схему
GRANT USAGE ON SCHEMA public TO client_user;

-- ========================================
-- 3. НАСТРОЙКА ROW LEVEL SECURITY (RLS)
-- Дополнительная безопасность на уровне строк
-- ========================================

-- ----------------------------------------
-- 3.1. RLS для таблицы Проекты
-- Клиент видит только свои проекты
-- ----------------------------------------

-- Включаем RLS для таблицы projects
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;

-- Политика для клиентов: видят только свои проекты
CREATE POLICY client_projects_policy ON projects
    FOR SELECT
    TO client_user
    USING (
        id_client IN (
            SELECT id_client 
            FROM clients 
            WHERE email = current_user
        )
    );

-- Политика для администратора: видит все
CREATE POLICY admin_projects_policy ON projects
    FOR ALL
    TO admin_user
    USING (true)
    WITH CHECK (true);

-- Политика для менеджера: видит все проекты
CREATE POLICY manager_projects_policy ON projects
    FOR ALL
    TO project_manager
    USING (true)
    WITH CHECK (true);

-- Политика для сотрудников: видят проекты, где они назначены
CREATE POLICY employee_projects_policy ON projects
    FOR SELECT
    TO employee_user
    USING (
        id_project IN (
            SELECT id_project 
            FROM project_assignments 
            WHERE id_employee IN (
                SELECT id_employee 
                FROM employees 
                WHERE email = current_user
            )
        )
    );

-- ----------------------------------------
-- 3.2. RLS для таблицы Задачи
-- ----------------------------------------

ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;

-- Политика для клиентов: видят задачи только своих проектов
CREATE POLICY client_tasks_policy ON tasks
    FOR SELECT
    TO client_user
    USING (
        id_project IN (
            SELECT p.id_project 
            FROM projects p
            JOIN clients c ON p.id_client = c.id_client
            WHERE c.email = current_user
        )
    );

-- Политика для сотрудников: видят и редактируют задачи своих проектов
CREATE POLICY employee_tasks_policy ON tasks
    FOR ALL
    TO employee_user
    USING (
        id_project IN (
            SELECT id_project 
            FROM project_assignments 
            WHERE id_employee IN (
                SELECT id_employee 
                FROM employees 
                WHERE email = current_user
            )
        )
    )
    WITH CHECK (
        id_project IN (
            SELECT id_project 
            FROM project_assignments 
            WHERE id_employee IN (
                SELECT id_employee 
                FROM employees 
                WHERE email = current_user
            )
        )
    );

-- Политика для менеджеров: видят все задачи
CREATE POLICY manager_tasks_policy ON tasks
    FOR SELECT
    TO project_manager
    USING (true);

-- Политика для администратора
CREATE POLICY admin_tasks_policy ON tasks
    FOR ALL
    TO admin_user
    USING (true)
    WITH CHECK (true);

-- ----------------------------------------
-- 3.3. RLS для таблицы Клиенты
-- ----------------------------------------

ALTER TABLE clients ENABLE ROW LEVEL SECURITY;

-- Клиент видит только свою запись
CREATE POLICY client_own_data_policy ON clients
    FOR SELECT
    TO client_user
    USING (email = current_user);

-- Менеджер видит всех клиентов
CREATE POLICY manager_clients_policy ON clients
    FOR ALL
    TO project_manager
    USING (true)
    WITH CHECK (true);

-- Администратор видит всех
CREATE POLICY admin_clients_policy ON clients
    FOR ALL
    TO admin_user
    USING (true)
    WITH CHECK (true);

-- ========================================
-- 4. СОЗДАНИЕ ПРИМЕРОВ ПОЛЬЗОВАТЕЛЕЙ
-- ========================================

-- Создание конкретных пользователей для тестирования

-- Администратор
CREATE USER admin_ivan PASSWORD 'secure_admin_pass' IN ROLE admin_user;
COMMENT ON ROLE admin_ivan IS 'Администратор Иван Иванов';

-- Менеджер проектов
CREATE USER manager_maria PASSWORD 'secure_manager_pass' IN ROLE project_manager;
COMMENT ON ROLE manager_maria IS 'Менеджер проектов Мария Петрова';

-- Сотрудники
CREATE USER employee_alexey PASSWORD 'secure_emp_pass' IN ROLE employee_user;
COMMENT ON ROLE employee_alexey IS 'Разработчик Алексей Сидоров';

CREATE USER employee_olga PASSWORD 'secure_emp_pass' IN ROLE employee_user;
COMMENT ON ROLE employee_olga IS 'Аналитик Ольга Смирнова';

-- Клиенты
CREATE USER client_company1 PASSWORD 'secure_client_pass' IN ROLE client_user;
COMMENT ON ROLE client_company1 IS 'Клиент - Компания 1';

-- ========================================
-- 5. ПРОВЕРКА СОЗДАННЫХ РОЛЕЙ И ПРАВ
-- ========================================

-- Вывести список всех ролей
-- SELECT rolname, rolsuper, rolcreatedb, rolcanlogin 
-- FROM pg_roles 
-- WHERE rolname IN ('admin_user', 'project_manager', 'employee_user', 'client_user');

-- Вывести права роли на таблицы
-- SELECT grantee, table_name, privilege_type
-- FROM information_schema.table_privileges
-- WHERE grantee IN ('admin_user', 'project_manager', 'employee_user', 'client_user')
-- ORDER BY grantee, table_name, privilege_type;

-- Вывести политики RLS
-- SELECT schemaname, tablename, policyname, roles, cmd, qual
-- FROM pg_policies
-- WHERE schemaname = 'public'
-- ORDER BY tablename, policyname;

-- ========================================
-- 6. УПРАВЛЕНИЕ РОЛЯМИ
-- ========================================

-- Изменение пароля пользователя
-- ALTER USER admin_ivan WITH PASSWORD 'new_secure_password';

-- Отзыв прав у роли
-- REVOKE SELECT ON tasks FROM client_user;

-- Добавление дополнительных прав
-- GRANT DELETE ON tasks TO project_manager;

-- Удаление пользователя
-- DROP USER IF EXISTS employee_alexey;

-- Удаление роли (сначала нужно удалить всех пользователей в этой роли)
-- DROP ROLE IF EXISTS employee_user;

-- ========================================
-- 7. АУДИТ И БЕЗОПАСНОСТЬ
-- ========================================

-- Создание таблицы для логирования действий пользователей
CREATE TABLE IF NOT EXISTS security_audit_log (
    id_log SERIAL PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    action_type VARCHAR(50) NOT NULL,
    table_name VARCHAR(100),
    record_id INT,
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    details TEXT
);

-- Функция для логирования действий
CREATE OR REPLACE FUNCTION log_security_action()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO security_audit_log (username, action_type, table_name, record_id, details)
    VALUES (
        current_user,
        TG_OP,
        TG_TABLE_NAME,
        CASE 
            WHEN TG_OP = 'DELETE' THEN OLD.id_task
            ELSE NEW.id_task
        END,
        CASE 
            WHEN TG_OP = 'INSERT' THEN 'Новая задача создана'
            WHEN TG_OP = 'UPDATE' THEN 'Задача обновлена'
            WHEN TG_OP = 'DELETE' THEN 'Задача удалена'
        END
    );
    
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Триггер для логирования действий с задачами
CREATE TRIGGER trg_audit_tasks
    AFTER INSERT OR UPDATE OR DELETE ON tasks
    FOR EACH ROW
    EXECUTE FUNCTION log_security_action();

-- Права на таблицу аудита
GRANT SELECT ON security_audit_log TO admin_user;
GRANT SELECT ON security_audit_log TO project_manager;

-- ========================================
-- ПРИМЕРЫ ИСПОЛЬЗОВАНИЯ
-- ========================================

/*
-- 1. Подключение под пользователем-менеджером:
-- psql -U manager_maria -d project_management_db

-- 2. Проверка прав текущего пользователя:
SELECT current_user;

-- 3. Просмотр доступных таблиц:
\dt

-- 4. Попытка выполнить операцию в рамках своих прав:
SELECT * FROM clients;
INSERT INTO clients (company_name, contact_person, email, phone) 
VALUES ('Новая компания', 'Петр Петров', 'petr@company.com', '+79001234567');

-- 5. Просмотр логов аудита (только для admin и manager):
SELECT * FROM security_audit_log ORDER BY action_timestamp DESC LIMIT 10;
*/

-- ========================================
-- ЗАВЕРШЕНИЕ
-- ========================================

-- Финальное сообщение
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'НАСТРОЙКА БЕЗОПАСНОСТИ ЗАВЕРШЕНА';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Созданы роли:';
    RAISE NOTICE '  - admin_user (Администратор)';
    RAISE NOTICE '  - project_manager (Менеджер проектов)';
    RAISE NOTICE '  - employee_user (Сотрудник)';
    RAISE NOTICE '  - client_user (Клиент)';
    RAISE NOTICE '';
    RAISE NOTICE 'Настроены права доступа и политики RLS';
    RAISE NOTICE 'Создана система аудита действий';
    RAISE NOTICE '========================================';
END $$;
