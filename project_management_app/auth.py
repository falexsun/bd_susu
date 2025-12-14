"""
Модуль для работы с аутентификацией пользователей
"""

from werkzeug.security import generate_password_hash, check_password_hash
from database import execute_query
from datetime import datetime


def create_user(username, email, password, full_name, role, employee_id=None, client_id=None):
    """
    Создание нового пользователя
    
    Args:
        username (str): Имя пользователя
        email (str): Email
        password (str): Пароль (будет захэширован)
        full_name (str): Полное имя
        role (str): Роль пользователя
        employee_id (int, optional): ID сотрудника
        client_id (int, optional): ID клиента
    
    Returns:
        dict: Данные созданного пользователя или None при ошибке
    """
    try:
        password_hash = generate_password_hash(password)
        
        query = '''
            INSERT INTO users (username, email, password_hash, full_name, role, employee_id, client_id)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            RETURNING id_user, username, email, full_name, role
        '''
        
        result = execute_query(
            query,
            (username, email, password_hash, full_name, role, employee_id, client_id),
            role='admin_user',
            fetch_one=True
        )
        
        return result
        
    except Exception as e:
        print(f"Ошибка создания пользователя: {e}")
        return None


def verify_user(username, password):
    """
    Проверка учетных данных пользователя
    
    Args:
        username (str): Имя пользователя
        password (str): Пароль
    
    Returns:
        dict: Данные пользователя если аутентификация успешна, иначе None
    """
    try:
        query = '''
            SELECT id_user, username, email, password_hash, full_name, role, 
                   employee_id, client_id, is_active
            FROM users
            WHERE username = %s AND is_active = TRUE
        '''
        
        user = execute_query(query, (username,), role='admin_user', fetch_one=True)
        
        if user and check_password_hash(user['password_hash'], password):
            # Обновляем время последнего входа
            update_query = 'UPDATE users SET last_login = %s WHERE id_user = %s'
            execute_query(update_query, (datetime.now(), user['id_user']), 
                         role='admin_user', fetch_all=False)
            
            # Удаляем хэш пароля из возвращаемых данных
            user_data = dict(user)
            del user_data['password_hash']
            return user_data
        
        return None
        
    except Exception as e:
        print(f"Ошибка проверки пользователя: {e}")
        return None


def get_user_by_id(user_id):
    """
    Получение пользователя по ID
    
    Args:
        user_id (int): ID пользователя
    
    Returns:
        dict: Данные пользователя или None
    """
    try:
        query = '''
            SELECT id_user, username, email, full_name, role, 
                   employee_id, client_id, is_active, created_at, last_login
            FROM users
            WHERE id_user = %s
        '''
        
        return execute_query(query, (user_id,), role='admin_user', fetch_one=True)
        
    except Exception as e:
        print(f"Ошибка получения пользователя: {e}")
        return None


def get_user_by_username(username):
    """
    Получение пользователя по имени пользователя
    
    Args:
        username (str): Имя пользователя
    
    Returns:
        dict: Данные пользователя или None
    """
    try:
        query = '''
            SELECT id_user, username, email, full_name, role, 
                   employee_id, client_id, is_active, created_at, last_login
            FROM users
            WHERE username = %s
        '''
        
        return execute_query(query, (username,), role='admin_user', fetch_one=True)
        
    except Exception as e:
        print(f"Ошибка получения пользователя: {e}")
        return None


def update_password(user_id, new_password):
    """
    Обновление пароля пользователя
    
    Args:
        user_id (int): ID пользователя
        new_password (str): Новый пароль
    
    Returns:
        bool: True если успешно, иначе False
    """
    try:
        password_hash = generate_password_hash(new_password)
        query = 'UPDATE users SET password_hash = %s WHERE id_user = %s'
        execute_query(query, (password_hash, user_id), role='admin_user', fetch_all=False)
        return True
        
    except Exception as e:
        print(f"Ошибка обновления пароля: {e}")
        return False


def deactivate_user(user_id):
    """
    Деактивация пользователя
    
    Args:
        user_id (int): ID пользователя
    
    Returns:
        bool: True если успешно, иначе False
    """
    try:
        query = 'UPDATE users SET is_active = FALSE WHERE id_user = %s'
        execute_query(query, (user_id,), role='admin_user', fetch_all=False)
        return True
        
    except Exception as e:
        print(f"Ошибка деактивации пользователя: {e}")
        return False
