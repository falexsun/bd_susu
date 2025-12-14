@echo off
chcp 65001 >nul
echo ========================================
echo ИСПРАВЛЕНИЕ ВСЕХ ПРОБЛЕМ БАЗЫ ДАННЫХ
echo ========================================
echo.

echo Этот скрипт исправит:
echo   1. Проблему с ENUM типами (неверное значение "Активный")
echo   2. Права доступа для роли admin_user
echo.
echo ВАЖНО: Убедитесь, что PostgreSQL запущен!
echo.
pause

echo.
echo ========================================
echo Шаг 1: Проверка значений ENUM типов
echo ========================================
psql -U postgres -d project_management_db -f check_enum_values.sql
echo.

pause

echo.
echo ========================================
echo Шаг 2: Исправление ENUM типов
echo ========================================
psql -U postgres -d project_management_db -f fix_enum_encoding.sql
echo.

echo ========================================
echo Шаг 3: Исправление прав доступа
echo ========================================
psql -U postgres -d project_management_db -f fix_admin_permissions.sql
echo.

echo ========================================
echo Шаг 4: Финальная проверка
echo ========================================
psql -U postgres -d project_management_db -f check_permissions.sql
echo.

echo ========================================
echo ГОТОВО! ВСЕ ПРОБЛЕМЫ ИСПРАВЛЕНЫ!
echo ========================================
echo.
echo Теперь перезапустите веб-приложение:
echo   cd project_management_app
echo   python app.py
echo.
echo Откройте в браузере: http://localhost:5000
echo.
pause
