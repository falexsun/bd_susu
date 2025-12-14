@echo off
chcp 65001 >nul
echo ========================================
echo БЫСТРАЯ ИНИЦИАЛИЗАЦИЯ БД
echo ========================================
echo.

echo Шаг 1: Установка кодировки консоли в UTF-8...
chcp 65001

echo.
echo Шаг 2: Подключение к PostgreSQL и инициализация...
psql -U postgres -c "DROP DATABASE IF EXISTS project_management_db;"
psql -U postgres -c "CREATE DATABASE project_management_db WITH ENCODING 'UTF8' TEMPLATE template0 LC_COLLATE='C' LC_CTYPE='C';"
psql -U postgres -d project_management_db -c "SET client_encoding = 'UTF8';"
psql -U postgres -d project_management_db -f "init_database.sql"
psql -U postgres -d project_management_db -f "security_setup.sql"

echo.
echo ========================================
echo ИНИЦИАЛИЗАЦИЯ ЗАВЕРШЕНА!
echo ========================================
echo.
echo Теперь вы можете запустить приложение:
echo   python project_management_app\app.py
echo.
pause
