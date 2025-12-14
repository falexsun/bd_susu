-- ИСПРАВЛЕНИЕ ПОЛИТИК RLS ДЛЯ ВСЕХ РОЛЕЙ
-- ========================================

-- 1. ПОЛИТИКИ ДЛЯ ТАБЛИЦЫ PROJECTS
-- ========================================

-- Политика для администраторов (полный доступ)
CREATE POLICY admin_projects_policy ON projects FOR ALL TO admin_user USING (true)
WITH
    CHECK (true);

-- Политика для менеджеров проектов (полный доступ)
CREATE POLICY manager_projects_policy ON projects FOR ALL TO project_manager USING (true)
WITH
    CHECK (true);

-- Политика для сотрудников (доступ к своим проектам)
CREATE POLICY employee_projects_select ON projects FOR
SELECT TO employee_user USING (
        id_project IN (
            SELECT id_project
            FROM project_assignments
            WHERE
                id_employee IN (
                    SELECT id_employee
                    FROM employees
                    WHERE
                        email = CURRENT_USER
                )
        )
    );

-- 2. ПОЛИТИКИ ДЛЯ ТАБЛИЦЫ TASKS
-- ========================================

-- Политика для администраторов
CREATE POLICY admin_tasks_policy ON tasks FOR ALL TO admin_user USING (true)
WITH
    CHECK (true);

-- Политика для менеджеров проектов (только чтение)
CREATE POLICY manager_tasks_select ON tasks FOR
SELECT TO project_manager USING (true);

-- Политика для сотрудников (полный доступ к задачам своих проектов)
CREATE POLICY employee_tasks_policy ON tasks FOR ALL TO employee_user USING (
    id_project IN (
        SELECT id_project
        FROM project_assignments
        WHERE
            id_employee IN (
                SELECT id_employee
                FROM employees
                WHERE
                    email = CURRENT_USER
            )
    )
)
WITH
    CHECK (
        id_project IN (
            SELECT id_project
            FROM project_assignments
            WHERE
                id_employee IN (
                    SELECT id_employee
                    FROM employees
                    WHERE
                        email = CURRENT_USER
                )
        )
    );

-- Политика для клиентов (только чтение задач своих проектов)
CREATE POLICY client_tasks_select ON tasks FOR
SELECT TO client_user USING (
        id_project IN (
            SELECT id_project
            FROM projects
            WHERE
                id_client IN (
                    SELECT id_client
                    FROM clients
                    WHERE
                        email = CURRENT_USER
                )
        )
    );

-- 3. ПОЛИТИКИ ДЛЯ ТАБЛИЦЫ CLIENTS
-- ========================================

-- Политика для администраторов
CREATE POLICY admin_clients_policy ON clients FOR ALL TO admin_user USING (true)
WITH
    CHECK (true);

-- Политика для менеджеров проектов
CREATE POLICY manager_clients_policy ON clients FOR ALL TO project_manager USING (true)
WITH
    CHECK (true);

-- Политика для клиентов (только свои данные, только чтение)
CREATE POLICY client_clients_select ON clients FOR
SELECT TO client_user USING (email = CURRENT_USER);

-- 4. ПОЛИТИКИ ДЛЯ ТАБЛИЦЫ EMPLOYEES
-- ========================================

-- Политика для администраторов
CREATE POLICY admin_employees_policy ON employees FOR ALL TO admin_user USING (true)
WITH
    CHECK (true);

-- Политика для менеджеров проектов
CREATE POLICY manager_employees_policy ON employees FOR ALL TO project_manager USING (true)
WITH
    CHECK (true);

-- Политика для сотрудников (чтение всех)
CREATE POLICY employee_employees_select ON employees FOR
SELECT TO employee_user USING (true);

-- 5. ПОЛИТИКИ ДЛЯ ТАБЛИЦЫ PROJECT_ASSIGNMENTS
-- ========================================

-- Политика для администраторов
CREATE POLICY admin_assignments_policy ON project_assignments FOR ALL TO admin_user USING (true)
WITH
    CHECK (true);

-- Политика для менеджеров проектов
CREATE POLICY manager_assignments_policy ON project_assignments FOR ALL TO project_manager USING (true)
WITH
    CHECK (true);

-- Политика для сотрудников (чтение своих назначений)
CREATE POLICY employee_assignments_select ON project_assignments FOR
SELECT TO employee_user USING (
        id_employee IN (
            SELECT id_employee
            FROM employees
            WHERE
                email = CURRENT_USER
        )
    );

-- 6. ПОЛИТИКИ ДЛЯ ТАБЛИЦЫ TASK_HISTORY
-- ========================================

-- Политика для администраторов
CREATE POLICY admin_history_policy ON task_history FOR ALL TO admin_user USING (true)
WITH
    CHECK (true);

-- Политика для менеджеров проектов
CREATE POLICY manager_history_policy ON task_history FOR ALL TO project_manager USING (true)
WITH
    CHECK (true);

-- Политика для сотрудников (доступ к истории задач своих проектов)
CREATE POLICY employee_history_policy ON task_history FOR ALL TO employee_user USING (
    id_task IN (
        SELECT id_task
        FROM tasks
        WHERE
            id_project IN (
                SELECT id_project
                FROM project_assignments
                WHERE
                    id_employee IN (
                        SELECT id_employee
                        FROM employees
                        WHERE
                            email = CURRENT_USER
                    )
            )
    )
)
WITH
    CHECK (
        id_task IN (
            SELECT id_task
            FROM tasks
            WHERE
                id_project IN (
                    SELECT id_project
                    FROM project_assignments
                    WHERE
                        id_employee IN (
                            SELECT id_employee
                            FROM employees
                            WHERE
                                email = CURRENT_USER
                        )
                )
        )
    );

-- Политика для клиентов (только чтение истории задач своих проектов)
CREATE POLICY client_history_select ON task_history FOR
SELECT TO client_user USING (
        id_task IN (
            SELECT id_task
            FROM tasks
            WHERE
                id_project IN (
                    SELECT id_project
                    FROM projects
                    WHERE
                        id_client IN (
                            SELECT id_client
                            FROM clients
                            WHERE
                                email = CURRENT_USER
                        )
                )
        )
    );

-- ГОТОВО: Все политики созданы