-- ========================================
-- ИСПРАВЛЕНИЕ ПРАВ ДЛЯ РОЛИ admin_user
-- ========================================

-- Этот скрипт нужно выполнить под пользователем postgres,
-- если роль admin_user не имеет доступа к таблицам

-- Выдаем полные права на все существующие таблицы
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_user;

-- Права на последовательности (для автоинкремента)
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_user;

-- Права на выполнение всех функций
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO admin_user;

-- Права на типы данных (ENUM)
GRANT USAGE ON TYPE project_status_enum TO admin_user;
GRANT USAGE ON TYPE task_status_enum TO admin_user;
GRANT USAGE ON TYPE priority_enum TO admin_user;
GRANT USAGE ON TYPE project_role_enum TO admin_user;

-- Права на схему public
GRANT USAGE ON SCHEMA public TO admin_user;

-- ВАЖНО: Настраиваем права по умолчанию для будущих таблиц
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT ALL PRIVILEGES ON TABLES TO admin_user;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT ALL PRIVILEGES ON SEQUENCES TO admin_user;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT EXECUTE ON FUNCTIONS TO admin_user;

-- Проверка назначенных прав
SELECT
    grantee,
    table_name,
    privilege_type
FROM information_schema.table_privileges
WHERE grantee = 'admin_user'
ORDER BY table_name, privilege_type;

-- Вывод сообщения об успехе
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'ПРАВА ДЛЯ РОЛИ admin_user ИСПРАВЛЕНЫ!';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Выданы права:';
    RAISE NOTICE '  - Полный доступ ко всем таблицам';
    RAISE NOTICE '  - Права на последовательности';
    RAISE NOTICE '  - Права на функции';
    RAISE NOTICE '  - Права на типы данных (ENUM)';
    RAISE NOTICE '  - Права по умолчанию для новых объектов';
    RAISE NOTICE '========================================';
END $$;
