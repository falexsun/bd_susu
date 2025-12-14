# Конфигурация подключения к базе данных PostgreSQL

import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    """Конфигурация приложения"""

    # Flask настройки
    SECRET_KEY = os.getenv('SECRET_KEY', 'dev-secret-key-change-in-production')

    # Настройки подключения к PostgreSQL
    DB_HOST = os.getenv('DB_HOST', 'localhost')
    DB_PORT = os.getenv('DB_PORT', '5432')
    DB_NAME = os.getenv('DB_NAME', 'project_management_db')
    DB_USER = os.getenv('DB_USER', 'postgres')  # Используем postgres (ИЗМЕНИТЕ если нужно)
    DB_PASSWORD = os.getenv('DB_PASSWORD', '68955')  # ИЗМЕНИТЕ НА ВАШ ПАРОЛЬ!

    # Роли пользователей
    ROLES = {
        'admin_user': 'Администратор',
        'project_manager': 'Менеджер проектов',
        'employee_user': 'Сотрудник',
        'client_user': 'Клиент'
    }

    # Роль по умолчанию
    DEFAULT_ROLE = 'admin_user'
