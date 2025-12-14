-- Быстрая инициализация через psql
-- Использование: psql -U postgres -f quick_setup.sql

\connect postgres DROP DATABASE IF EXISTS project_management_db;

CREATE DATABASE project_management_db
WITH
    ENCODING 'UTF8' TEMPLATE template0 LC_COLLATE = 'C' LC_CTYPE = 'C';

\connect project_management_db SET client_encoding = 'UTF8';

\i init_database.sql \i security_setup.sql