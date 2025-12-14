@echo off
chcp 65001 >nul
echo ========================================
echo ИСПРАВЛЕНИЕ ПРАВ ДЛЯ РОЛИ admin_user
echo ========================================
echo.

echo Этот скрипт исправит права доступа для роли admin_user
echo.
echo ВАЖНО: Убедитесь, что PostgreSQL запущен!
echo.
pause

echo.
echo Шаг 1: Проверка текущих прав...
echo ----------------------------------------
psql -U postgres -d project_management_db -f check_permissions.sql
echo.

echo Шаг 2: Исправление прав...
echo ----------------------------------------
psql -U postgres -d project_management_db -f fix_admin_permissions.sql
echo.

echo ========================================
echo ГОТОВО!
echo ========================================
echo.
echo Теперь перезапустите веб-приложение:
echo   python project_management_app/app.py
echo.
pause
