@echo off
chcp 65001 > nul
echo ================================================
echo Установка системы аутентификации
echo ================================================
echo.

echo [1/3] Создание таблицы users в базе данных...
set PGCLIENTENCODING=UTF8
psql -U postgres -d project_management_db -f create_users_table.sql
if %errorlevel% neq 0 (
    echo ОШИБКА: Не удалось создать таблицу users
    pause
    exit /b 1
)
echo ✓ Таблица users создана успешно
echo.

echo [2/3] Установка зависимостей Python...
cd project_management_app
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo ОШИБКА: Не удалось установить зависимости
    pause
    exit /b 1
)
echo ✓ Зависимости установлены
echo.

echo [3/3] Проверка конфигурации...
python -c "from auth import create_user; print('✓ Модуль auth загружен успешно')"
if %errorlevel% neq 0 (
    echo ОШИБКА: Проблема с модулем auth
    pause
    exit /b 1
)
echo.

echo ================================================
echo Установка завершена успешно!
echo ================================================
echo.
echo Для запуска приложения выполните:
echo   cd project_management_app
echo   python app.py
echo.
echo Затем откройте браузер: http://localhost:5000
echo.
echo Тестовые учетные данные:
echo   Администратор: admin / password123
echo   Менеджер: manager / password123
echo.
pause
