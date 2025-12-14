-- ========================================
-- ПРОВЕРКА ПРАВ РОЛЕЙ В БАЗЕ ДАННЫХ
-- ========================================

-- Проверяем, какие роли существуют
SELECT
    rolname AS "Роль",
    rolsuper AS "Суперпользователь",
    rolcreatedb AS "Создание БД",
    rolcanlogin AS "Вход"
FROM pg_roles
WHERE rolname IN ('admin_user', 'project_manager', 'employee_user', 'client_user')
ORDER BY rolname;

-- Проверяем права роли admin_user на таблицы
SELECT
    grantee AS "Роль",
    table_name AS "Таблица",
    string_agg(privilege_type, ', ') AS "Права"
FROM information_schema.table_privileges
WHERE grantee = 'admin_user'
  AND table_schema = 'public'
GROUP BY grantee, table_name
ORDER BY table_name;

-- Проверяем все таблицы в схеме public
SELECT
    tablename AS "Таблица"
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

-- Проверяем политики Row Level Security
SELECT
    schemaname AS "Схема",
    tablename AS "Таблица",
    policyname AS "Политика",
    array_to_string(roles, ', ') AS "Роли"
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;

-- Вывод информации
DO $$
DECLARE
    admin_table_count INT;
    total_table_count INT;
BEGIN
    -- Считаем, на сколько таблиц у admin_user есть права
    SELECT COUNT(DISTINCT table_name) INTO admin_table_count
    FROM information_schema.table_privileges
    WHERE grantee = 'admin_user' AND table_schema = 'public';

    -- Считаем общее количество таблиц
    SELECT COUNT(*) INTO total_table_count
    FROM pg_tables
    WHERE schemaname = 'public';

    RAISE NOTICE '========================================';
    RAISE NOTICE 'ПРОВЕРКА ПРАВ РОЛИ admin_user';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Всего таблиц в БД: %', total_table_count;
    RAISE NOTICE 'Таблиц с правами для admin_user: %', admin_table_count;

    IF admin_table_count = 0 THEN
        RAISE WARNING 'У роли admin_user НЕТ прав ни на одну таблицу!';
        RAISE NOTICE 'Запустите скрипт fix_admin_permissions.sql для исправления.';
    ELSIF admin_table_count < total_table_count THEN
        RAISE WARNING 'У роли admin_user есть права не на все таблицы!';
        RAISE NOTICE 'Запустите скрипт fix_admin_permissions.sql для исправления.';
    ELSE
        RAISE NOTICE 'Права назначены корректно!';
    END IF;

    RAISE NOTICE '========================================';
END $$;
