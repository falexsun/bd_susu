-- Проверка кодировки базы данных

-- 1. Проверить кодировку БД
SELECT datname, pg_encoding_to_char(encoding) as encoding
FROM pg_database
WHERE datname = 'project_management_db';

-- 2. Проверить кодировку клиента
SHOW client_encoding;

-- 3. Проверить кодировку сервера
SHOW server_encoding;

-- Если кодировка не UTF8, нужно пересоздать БД с правильной кодировкой:
-- DROP DATABASE IF EXISTS project_management_db;
-- CREATE DATABASE project_management_db WITH ENCODING 'UTF8' LC_COLLATE='Russian_Russia.1251' LC_CTYPE='Russian_Russia.1251';
