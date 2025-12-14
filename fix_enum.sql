-- Исправление ENUM с опечаткой

-- 1. Удалить старый тип (если есть зависимости, сначала удалите таблицы)
DROP TYPE IF EXISTS project_status_enum CASCADE;

-- 2. Создать правильный тип
CREATE TYPE project_status_enum AS ENUM ('Активный', 'Завершенный', 'Приостановленный');

-- 3. Если таблица projects уже существует, пересоздайте колонку:
-- ALTER TABLE projects DROP COLUMN IF EXISTS status;
-- ALTER TABLE projects ADD COLUMN status project_status_enum DEFAULT 'Активный' NOT NULL;
