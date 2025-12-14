-- ========================================
-- ИСПРАВЛЕНИЕ ENUM ТИПОВ С ПРАВИЛЬНОЙ КОДИРОВКОЙ
-- ========================================

-- ВНИМАНИЕ: Этот скрипт полностью пересоздаст ENUM типы
-- Все данные в таблицах будут сохранены

-- ========================================
-- 1. Создаем временные ENUM типы
-- ========================================

DO $$
BEGIN
    -- Удаляем временные типы если они существуют
    DROP TYPE IF EXISTS project_status_enum_new CASCADE;
    DROP TYPE IF EXISTS task_status_enum_new CASCADE;
    DROP TYPE IF EXISTS priority_enum_new CASCADE;
    DROP TYPE IF EXISTS project_role_enum_new CASCADE;

    -- Создаем новые ENUM типы с правильной кодировкой
    CREATE TYPE project_status_enum_new AS ENUM ('Активный', 'Завершенный', 'Приостановленный');
    CREATE TYPE task_status_enum_new AS ENUM ('Не начата', 'В работе', 'На проверке', 'Завершена', 'Отменена');
    CREATE TYPE priority_enum_new AS ENUM ('Низкий', 'Средний', 'Высокий', 'Критический');
    CREATE TYPE project_role_enum_new AS ENUM ('Менеджер', 'Разработчик', 'Аналитик', 'Тестировщик', 'Дизайнер');

    RAISE NOTICE 'Новые ENUM типы созданы успешно';
END $$;

-- ========================================
-- 2. Обновляем колонки таблиц
-- ========================================

-- Таблица projects - колонка status
ALTER TABLE projects
    ALTER COLUMN status TYPE project_status_enum_new
    USING status::text::project_status_enum_new;

-- Таблица tasks - колонки status и priority
ALTER TABLE tasks
    ALTER COLUMN status TYPE task_status_enum_new
    USING status::text::task_status_enum_new;

ALTER TABLE tasks
    ALTER COLUMN priority TYPE priority_enum_new
    USING priority::text::priority_enum_new;

-- Таблица project_assignments - колонка project_role
ALTER TABLE project_assignments
    ALTER COLUMN project_role TYPE project_role_enum_new
    USING project_role::text::project_role_enum_new;

-- Таблица task_history - колонки previous_status и new_status
ALTER TABLE task_history
    ALTER COLUMN previous_status TYPE task_status_enum_new
    USING previous_status::text::task_status_enum_new;

ALTER TABLE task_history
    ALTER COLUMN new_status TYPE task_status_enum_new
    USING new_status::text::task_status_enum_new;

-- ========================================
-- 3. Удаляем старые ENUM типы и переименовываем новые
-- ========================================

DO $$
BEGIN
    -- Удаляем старые типы
    DROP TYPE IF EXISTS project_status_enum CASCADE;
    DROP TYPE IF EXISTS task_status_enum CASCADE;
    DROP TYPE IF EXISTS priority_enum CASCADE;
    DROP TYPE IF EXISTS project_role_enum CASCADE;

    -- Переименовываем новые типы
    ALTER TYPE project_status_enum_new RENAME TO project_status_enum;
    ALTER TYPE task_status_enum_new RENAME TO task_status_enum;
    ALTER TYPE priority_enum_new RENAME TO priority_enum;
    ALTER TYPE project_role_enum_new RENAME TO project_role_enum;

    RAISE NOTICE 'Старые типы удалены, новые переименованы';
END $$;

-- ========================================
-- 4. Восстанавливаем значения по умолчанию
-- ========================================

ALTER TABLE projects
    ALTER COLUMN status SET DEFAULT 'Активный'::project_status_enum;

ALTER TABLE tasks
    ALTER COLUMN status SET DEFAULT 'Не начата'::task_status_enum;

ALTER TABLE tasks
    ALTER COLUMN priority SET DEFAULT 'Средний'::priority_enum;

-- ========================================
-- 5. Восстанавливаем права для ролей
-- ========================================

GRANT USAGE ON TYPE project_status_enum TO admin_user;
GRANT USAGE ON TYPE task_status_enum TO admin_user;
GRANT USAGE ON TYPE priority_enum TO admin_user;
GRANT USAGE ON TYPE project_role_enum TO admin_user;

GRANT USAGE ON TYPE project_status_enum TO project_manager;
GRANT USAGE ON TYPE task_status_enum TO project_manager;
GRANT USAGE ON TYPE priority_enum TO project_manager;
GRANT USAGE ON TYPE project_role_enum TO project_manager;

GRANT USAGE ON TYPE task_status_enum TO employee_user;
GRANT USAGE ON TYPE priority_enum TO employee_user;
GRANT USAGE ON TYPE project_status_enum TO employee_user;

GRANT USAGE ON TYPE project_status_enum TO client_user;
GRANT USAGE ON TYPE task_status_enum TO client_user;
GRANT USAGE ON TYPE priority_enum TO client_user;

-- ========================================
-- 6. Проверка результата
-- ========================================

DO $$
DECLARE
    enum_val TEXT;
    enum_values TEXT[];
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'ИСПРАВЛЕНИЕ ENUM ТИПОВ ЗАВЕРШЕНО!';
    RAISE NOTICE '========================================';

    -- Проверяем project_status_enum
    SELECT array_agg(e.enumlabel ORDER BY e.enumsortorder)
    INTO enum_values
    FROM pg_type t
    JOIN pg_enum e ON t.oid = e.enumtypid
    WHERE t.typname = 'project_status_enum';

    RAISE NOTICE 'Значения project_status_enum:';
    FOREACH enum_val IN ARRAY enum_values
    LOOP
        RAISE NOTICE '  - "%"', enum_val;
    END LOOP;

    RAISE NOTICE '========================================';
END $$;
