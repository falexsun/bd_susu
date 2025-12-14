-- ========================================
-- ПРОВЕРКА ЗНАЧЕНИЙ ENUM ТИПОВ
-- ========================================

-- Проверяем все ENUM типы и их значения
SELECT
    t.typname AS "Тип ENUM",
    e.enumlabel AS "Значение",
    e.enumsortorder AS "Порядок",
    length(e.enumlabel) AS "Длина",
    ascii(substring(e.enumlabel from 1 for 1)) AS "ASCII первого символа"
FROM pg_type t
JOIN pg_enum e ON t.oid = e.enumtypid
WHERE t.typname IN ('project_status_enum', 'task_status_enum', 'priority_enum', 'project_role_enum')
ORDER BY t.typname, e.enumsortorder;

-- Проверяем конкретно project_status_enum
DO $$
DECLARE
    enum_values TEXT[];
    enum_val TEXT;
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'ЗНАЧЕНИЯ project_status_enum:';
    RAISE NOTICE '========================================';

    SELECT array_agg(e.enumlabel ORDER BY e.enumsortorder)
    INTO enum_values
    FROM pg_type t
    JOIN pg_enum e ON t.oid = e.enumtypid
    WHERE t.typname = 'project_status_enum';

    IF enum_values IS NOT NULL THEN
        FOREACH enum_val IN ARRAY enum_values
        LOOP
            RAISE NOTICE 'Значение: "%" (длина: %, ASCII первого: %)',
                enum_val,
                length(enum_val),
                ascii(substring(enum_val from 1 for 1));
        END LOOP;
    ELSE
        RAISE WARNING 'ENUM project_status_enum не найден или пуст!';
    END IF;

    RAISE NOTICE '========================================';
END $$;

-- Проверяем данные в таблице projects
SELECT
    status AS "Статус в таблице",
    COUNT(*) AS "Количество",
    length(status::text) AS "Длина"
FROM projects
GROUP BY status
ORDER BY status;
