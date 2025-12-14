-- ========================================
-- ПОЛНАЯ ИНИЦИАЛИЗАЦИЯ БД
-- Система управления проектами
-- ========================================

-- ========================================
-- 1. ДОМЕНЫ
-- ========================================

CREATE DOMAIN price_type AS DECIMAL(15, 2) CHECK (VALUE >= 0);

CREATE DOMAIN name_type AS VARCHAR(100) NOT NULL;

CREATE DOMAIN email_type AS VARCHAR(100) CHECK (
    VALUE ~ * '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
);

CREATE DOMAIN phone_type AS VARCHAR(20) CHECK (VALUE ~ '^(\+7|8)[0-9]{10}$');

-- ========================================
-- 2. ПЕРЕЧИСЛЕНИЯ (ENUM)
-- ========================================

-- Статус проекта (ИСПРАВЛЕНА ОПЕЧАТКА: Активный вместо Акxтивный)
CREATE TYPE project_status_enum AS ENUM ('Активный', 'Завершенный', 'Приостановленный');

-- Статус задачи
CREATE TYPE task_status_enum AS ENUM ('Не начата', 'В работе', 'На проверке', 'Завершена', 'Отменена');

-- Приоритет
CREATE TYPE priority_enum AS ENUM ('Низкий', 'Средний', 'Высокий', 'Критический');

-- Роль в проекте
CREATE TYPE project_role_enum AS ENUM ('Менеджер', 'Разработчик', 'Аналитик', 'Тестировщик', 'Дизайнер');

-- ========================================
-- 3. ТАБЛИЦЫ
-- ========================================

-- КЛИЕНТЫ
CREATE TABLE clients (
    id_client SERIAL PRIMARY KEY,
    company_name name_type,
    contact_person name_type,
    email email_type UNIQUE,
    phone phone_type NOT NULL
);

-- СОТРУДНИКИ
CREATE TABLE employees (
    id_employee SERIAL PRIMARY KEY,
    full_name name_type,
    position VARCHAR(100) NOT NULL,
    email email_type UNIQUE,
    phone phone_type,
    hire_date DATE NOT NULL
);

-- ПРОЕКТЫ
CREATE TABLE projects (
    id_project SERIAL PRIMARY KEY,
    project_name VARCHAR(200) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    budget price_type NOT NULL,
    status project_status_enum DEFAULT 'Активный' NOT NULL,
    id_client INT NOT NULL REFERENCES clients (id_client) ON DELETE CASCADE,
    CHECK (
        end_date IS NULL
        OR end_date >= start_date
    )
);

-- НАЗНАЧЕНИЯ НА ПРОЕКТЫ
CREATE TABLE project_assignments (
    id_assignment SERIAL PRIMARY KEY,
    id_employee INT NOT NULL REFERENCES employees (id_employee) ON DELETE CASCADE,
    id_project INT NOT NULL REFERENCES projects (id_project) ON DELETE CASCADE,
    project_role project_role_enum NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    UNIQUE (id_employee, id_project),
    CHECK (
        end_date IS NULL
        OR end_date >= start_date
    )
);

-- ЗАДАЧИ
CREATE TABLE tasks (
    id_task SERIAL PRIMARY KEY,
    task_name VARCHAR(200) NOT NULL,
    description TEXT,
    status task_status_enum DEFAULT 'Не начата' NOT NULL,
    priority priority_enum DEFAULT 'Средний' NOT NULL,
    deadline DATE NOT NULL,
    id_project INT NOT NULL REFERENCES projects (id_project) ON DELETE CASCADE,
    id_responsible INT REFERENCES employees (id_employee) ON DELETE SET NULL
);

-- ИСТОРИЯ ИЗМЕНЕНИЙ
CREATE TABLE task_history (
    id_history SERIAL PRIMARY KEY,
    id_task INT NOT NULL REFERENCES tasks (id_task) ON DELETE CASCADE,
    previous_status task_status_enum,
    new_status task_status_enum NOT NULL,
    change_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    id_employee INT NOT NULL REFERENCES employees (id_employee) ON DELETE RESTRICT,
    comment TEXT
);

-- ========================================
-- 4. ПОЛЬЗОВАТЕЛЬСКИЕ ФУНКЦИИ
-- ========================================

-- Функция получения статистики по проекту
CREATE OR REPLACE FUNCTION get_project_statistics(p_project_id INT)
RETURNS TABLE (
    project_name VARCHAR(200),
    client_name VARCHAR(100),
    total_tasks BIGINT,
    completed_tasks BIGINT,
    in_progress_tasks BIGINT,
    team_size BIGINT,
    progress_percent DECIMAL(5,2)
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        p.project_name,
        c.company_name,
        COUNT(t.id_task),
        COUNT(t.id_task) FILTER (WHERE t.status = 'Завершена'),
        COUNT(t.id_task) FILTER (WHERE t.status = 'В работе'),
        (SELECT COUNT(DISTINCT pa.id_employee)
         FROM project_assignments pa
         WHERE pa.id_project = p_project_id),
        CASE
            WHEN COUNT(t.id_task) = 0 THEN 0.00
            ELSE ROUND((COUNT(t.id_task) FILTER (WHERE t.status = 'Завершена')::DECIMAL
                 / COUNT(t.id_task)) * 100, 2)
        END
    FROM projects p
    JOIN clients c ON p.id_client = c.id_client
    LEFT JOIN tasks t ON p.id_project = t.id_project
    WHERE p.id_project = p_project_id
    GROUP BY p.project_name, c.company_name;
END;
$$ LANGUAGE plpgsql;

-- Функция получения просроченных задач
CREATE OR REPLACE FUNCTION get_overdue_tasks(p_project_id INT DEFAULT NULL)
RETURNS TABLE (
    task_id INT,
    task_name VARCHAR(200),
    project_name VARCHAR(200),
    deadline DATE,
    days_overdue INT,
    responsible_name VARCHAR(100)
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        t.id_task,
        t.task_name,
        p.project_name,
        t.deadline,
        (CURRENT_DATE - t.deadline)::INT,
        e.full_name
    FROM tasks t
    JOIN projects p ON t.id_project = p.id_project
    LEFT JOIN employees e ON t.id_responsible = e.id_employee
    WHERE t.deadline < CURRENT_DATE
      AND t.status NOT IN ('Завершена', 'Отменена')
      AND (p_project_id IS NULL OR t.id_project = p_project_id)
    ORDER BY t.deadline;
END;
$$ LANGUAGE plpgsql;

-- ========================================
-- 5. ТРИГГЕРНЫЕ ФУНКЦИИ
-- ========================================

-- Проверка дат
CREATE OR REPLACE FUNCTION check_dates_validity()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_TABLE_NAME = 'projects' THEN
        IF NEW.end_date IS NOT NULL AND NEW.end_date < NEW.start_date THEN
            RAISE EXCEPTION 'Дата окончания проекта (%) не может быть раньше даты начала (%)',
                NEW.end_date, NEW.start_date;
        END IF;
    END IF;

    IF TG_TABLE_NAME = 'project_assignments' THEN
        IF NEW.end_date IS NOT NULL AND NEW.end_date < NEW.start_date THEN
            RAISE EXCEPTION 'Дата окончания участия (%) не может быть раньше даты начала (%)',
                NEW.end_date, NEW.start_date;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Проверка дедлайна задачи
CREATE OR REPLACE FUNCTION check_task_deadline()
RETURNS TRIGGER AS $$
DECLARE
    project_start DATE;
    project_end DATE;
BEGIN
    SELECT start_date, end_date INTO project_start, project_end
    FROM projects
    WHERE id_project = NEW.id_project;

    IF NEW.deadline < project_start THEN
        RAISE EXCEPTION 'Срок исполнения задачи (%) не может быть раньше даты начала проекта (%)',
            NEW.deadline, project_start;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ========================================
-- 6. СОЗДАНИЕ ТРИГГЕРОВ
-- ========================================

CREATE TRIGGER trg_check_project_dates
    BEFORE INSERT OR UPDATE ON projects
    FOR EACH ROW
    EXECUTE FUNCTION check_dates_validity();

CREATE TRIGGER trg_check_assignment_dates
    BEFORE INSERT OR UPDATE ON project_assignments
    FOR EACH ROW
    EXECUTE FUNCTION check_dates_validity();

CREATE TRIGGER trg_check_task_deadline
    BEFORE INSERT OR UPDATE ON tasks
    FOR EACH ROW
    EXECUTE FUNCTION check_task_deadline();

-- ========================================
-- 7. ТЕСТОВЫЕ ДАННЫЕ
-- ========================================

-- Клиенты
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
        'client1@test.com',
        '+79001234567'
    ),
    (
        'АО "ИнфоСистемы"',
        'Сидорова Анна Ивановна',
        'client2@test.com',
        '+79007654321'
    ),
    (
        'ИП Иванов',
        'Иванов Иван Иванович',
        'client3@test.com',
        '+79009876543'
    );

-- Сотрудники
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
        'alexey@company.com',
        '+79001111111',
        '2023-01-15'
    ),
    (
        'Козлова Ольга Сергеевна',
        'Аналитик',
        'olga@company.com',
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

-- Проекты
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

-- Назначения на проекты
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
    ),
    (
        2,
        1,
        'Аналитик',
        '2024-01-01',
        NULL
    ),
    (
        3,
        2,
        'Тестировщик',
        '2024-02-01',
        NULL
    ),
    (
        4,
        2,
        'Дизайнер',
        '2024-02-01',
        NULL
    ),
    (
        1,
        3,
        'Разработчик',
        '2024-03-01',
        NULL
    );

-- Задачи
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
    ),
    (
        'Анализ требований',
        'Собрать требования к ERP системе',
        'В работе',
        'Критический',
        '2024-04-01',
        3,
        2
    );

-- Сообщение об успехе
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'БАЗА ДАННЫХ УСПЕШНО ИНИЦИАЛИЗИРОВАНА!';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Создано:';
    RAISE NOTICE '  - 4 домена';
    RAISE NOTICE '  - 4 ENUM типа';
    RAISE NOTICE '  - 6 таблиц';
    RAISE NOTICE '  - 2 пользовательские функции';
    RAISE NOTICE '  - 3 триггера';
    RAISE NOTICE '  - Тестовые данные';
    RAISE NOTICE '========================================';
END $$;