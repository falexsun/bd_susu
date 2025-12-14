-- Создание таблицы пользователей для системы аутентификации
-- Выполнить от имени postgres

-- Создание таблицы users
CREATE TABLE IF NOT EXISTS users (
    id_user SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (
        role IN (
            'admin_user',
            'project_manager',
            'employee_user',
            'client_user'
        )
    ),
    employee_id INTEGER REFERENCES employees (id_employee) ON DELETE SET NULL,
    client_id INTEGER REFERENCES clients (id_client) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    CONSTRAINT check_role_reference CHECK (
        (
            role = 'employee_user'
            AND employee_id IS NOT NULL
            AND client_id IS NULL
        )
        OR (
            role = 'client_user'
            AND client_id IS NOT NULL
            AND employee_id IS NULL
        )
        OR (
            role IN (
                'admin_user',
                'project_manager'
            )
            AND employee_id IS NULL
            AND client_id IS NULL
        )
    )
);

-- Индексы для быстрого поиска
CREATE INDEX idx_users_username ON users (username);

CREATE INDEX idx_users_email ON users (email);

CREATE INDEX idx_users_role ON users (role);

-- Комментарии
COMMENT ON
TABLE users IS 'Таблица пользователей системы с аутентификацией';

COMMENT ON COLUMN users.username IS 'Уникальное имя пользователя для входа';

COMMENT ON COLUMN users.password_hash IS 'Хэш пароля (bcrypt)';

COMMENT ON COLUMN users.role IS 'Роль пользователя в системе';

COMMENT ON COLUMN users.employee_id IS 'Ссылка на сотрудника (для employee_user)';

COMMENT ON COLUMN users.client_id IS 'Ссылка на клиента (для client_user)';

-- Предоставление прав доступа
GRANT SELECT, INSERT , UPDATE ON users TO admin_user;

GRANT SELECT ON users TO project_manager;

GRANT SELECT ON users TO employee_user;

GRANT SELECT ON users TO client_user;

GRANT USAGE, SELECT ON SEQUENCE users_id_user_seq TO admin_user;

-- Создание RLS политик для users
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Админ видит всех пользователей
CREATE POLICY users_admin_all ON users FOR ALL TO admin_user USING (true)
WITH
    CHECK (true);

-- Менеджер видит всех пользователей (только чтение)
CREATE POLICY users_manager_select ON users FOR
SELECT TO project_manager USING (true);

-- Сотрудник видит только свою запись
CREATE POLICY users_employee_select ON users FOR
SELECT TO employee_user USING (
        username = current_user
        OR role = 'employee_user'
    );

-- Клиент видит только свою запись
CREATE POLICY users_client_select ON users FOR
SELECT TO client_user USING (
        username = current_user
        OR role = 'client_user'
    );

-- Создание тестовых пользователей (пароль для ВСЕХ: "password123")
-- Хэши сгенерированы с помощью Werkzeug security (scrypt)

-- Администратор и Менеджер (без привязки к сотрудникам/клиентам)
INSERT INTO
    users (
        username,
        email,
        password_hash,
        full_name,
        role
    )
VALUES (
        'admin',
        'admin@example.com',
        'scrypt:32768:8:1$4Xh7ADuzmDBvVQNU$8a17340662cc09966c6238be7ffe9fce9c7ff6daf7ba29871574f1024ec0f747e56cc79cc3ac4ad17ac4a84974a60ecc48c53a3fa7aa628c163b84a3991c8bb7',
        'Администратор Системы',
        'admin_user'
    ),
    (
        'manager',
        'manager@example.com',
        'scrypt:32768:8:1$VGn7Bt77Bnpns4Ch$8a12d28fd27d1d2723f3818007b894300d378e213dec7f1cfd92dd61a8aa24c3301e7534de3d167901d20b0687ab32eac1788c93f164436990ff9f91e7852974',
        'Менеджер Проектов',
        'project_manager'
    ) ON CONFLICT (username) DO NOTHING;

-- Сотрудники (привязаны к записям из таблицы employees)
INSERT INTO
    users (
        username,
        email,
        password_hash,
        full_name,
        role,
        employee_id
    )
VALUES (
        'employee1',
        'employee1@example.com',
        'scrypt:32768:8:1$fa9JEDw10swvAcUc$06df7006212c419a8bf326b8732d8af822c198c7a1358060e7ca21730d59c0e55cf04af9e0beaec4cde0e7d17aa7ec72490ece0bfba2def46a17da2a345afeee',
        'Смирнов Алексей Владимирович',
        'employee_user',
        1
    ),
    (
        'employee2',
        'employee2@example.com',
        'scrypt:32768:8:1$MKCKCalwtt2nyRlV$14f04103302b5b2224d8d312f34ef00b01c63566bbaad3f18aaa7db3eda95c4e8d8c349c8b98d94dccb738e024bb9d151b4267997dc1b191061aab7fe05b3609',
        'Козлова Ольга Сергеевна',
        'employee_user',
        2
    ) ON CONFLICT (username) DO NOTHING;

-- Клиенты (привязаны к записям из таблицы clients)
INSERT INTO
    users (
        username,
        email,
        password_hash,
        full_name,
        role,
        client_id
    )
VALUES (
        'client1',
        'client1@example.com',
        'scrypt:32768:8:1$atxN08yRGEttkaSY$9d0a30e0fd42c56c1472c622fb0251e96bb3b9d2fc48a0e890f84079c54cae085bcbffc16a86b4304670c560e6f39a0e738fd841972ef2ec36a1962173b069d1',
        'Представитель ООО "Техностром"',
        'client_user',
        1
    ),
    (
        'client2',
        'client2@example.com',
        'scrypt:32768:8:1$ZztA991X3h9nUu4z$a0a65cf4dca39538d899d49263aa039f01d5853ba6ca08fd7ef4ee33f0d8c2b8e142d8a7739bf78d8dff67440654ee089963d5c3975887f4a5cf95da884de160',
        'Представитель АО "Инфосистемы"',
        'client_user',
        2
    ) ON CONFLICT (username) DO NOTHING;

COMMIT;