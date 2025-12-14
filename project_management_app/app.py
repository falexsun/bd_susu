"""
Веб-приложение для демонстрации базы данных "Система управления проектами"
Python + Flask + PostgreSQL
"""

from flask import Flask, render_template, request, redirect, url_for, flash, session
from functools import wraps
from config import Config
from database import execute_query, execute_function, get_enum_values
from auth import create_user, verify_user, get_user_by_id
from datetime import datetime

app = Flask(__name__)
app.config.from_object(Config)


# ============================================
# MIDDLEWARE И ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
# ============================================

def login_required(f):
    """Декоратор для проверки аутентификации"""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            flash('Пожалуйста, войдите в систему для доступа к этой странице', 'warning')
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated_function


@app.context_processor
def inject_globals():
    """Добавляет глобальные переменные в контекст шаблонов"""
    user_data = None
    if 'user_id' in session:
        user_data = get_user_by_id(session['user_id'])
    
    return {
        'current_user': user_data,
        'current_role': session.get('role', Config.DEFAULT_ROLE),
        'role_name': Config.ROLES.get(session.get('role', Config.DEFAULT_ROLE)),
        'roles': Config.ROLES,
        'is_authenticated': 'user_id' in session
    }


def get_current_role():
    """Получить текущую роль из сессии"""
    return session.get('role', Config.DEFAULT_ROLE)


# ============================================
# АУТЕНТИФИКАЦИЯ
# ============================================

@app.route('/login', methods=['GET', 'POST'])
def login():
    """Страница входа в систему"""
    if request.method == 'POST':
        username = request.form.get('username')
        password = request.form.get('password')
        
        user = verify_user(username, password)
        
        if user:
            session['user_id'] = user['id_user']
            session['username'] = user['username']
            session['role'] = user['role']
            session['full_name'] = user['full_name']
            
            flash(f'Добро пожаловать, {user["full_name"]}!', 'success')
            return redirect(url_for('index'))
        else:
            flash('Неверное имя пользователя или пароль', 'danger')
    
    return render_template('login.html')


@app.route('/register', methods=['GET', 'POST'])
def register():
    """Страница регистрации"""
    if request.method == 'POST':
        username = request.form.get('username')
        email = request.form.get('email')
        password = request.form.get('password')
        confirm_password = request.form.get('confirm_password')
        full_name = request.form.get('full_name')
        role = request.form.get('role')
        
        # Валидация
        if not all([username, email, password, full_name, role]):
            flash('Все поля обязательны для заполнения', 'danger')
            return render_template('register.html', roles=Config.ROLES)
        
        if password != confirm_password:
            flash('Пароли не совпадают', 'danger')
            return render_template('register.html', roles=Config.ROLES)
        
        if len(password) < 6:
            flash('Пароль должен содержать минимум 6 символов', 'danger')
            return render_template('register.html', roles=Config.ROLES)
        
        # Создание пользователя
        user = create_user(username, email, password, full_name, role)
        
        if user:
            flash('Регистрация успешна! Теперь вы можете войти в систему', 'success')
            return redirect(url_for('login'))
        else:
            flash('Ошибка регистрации. Возможно, пользователь с таким именем или email уже существует', 'danger')
    
    return render_template('register.html', roles=Config.ROLES)


@app.route('/logout')
def logout():
    """Выход из системы"""
    username = session.get('username', 'Пользователь')
    session.clear()
    flash(f'До свидания, {username}!', 'info')
    return redirect(url_for('login'))


# ============================================
# ГЛАВНАЯ СТРАНИЦА (DASHBOARD)
# ============================================

@app.route('/')
@login_required
def index():
    """Главная страница с дашбордом"""
    try:
        role = get_current_role()

        # Получаем статистику
        projects_count = execute_query(
            'SELECT COUNT(*) as count FROM projects',
            role=role, fetch_one=True
        )

        clients_count = execute_query(
            'SELECT COUNT(*) as count FROM clients',
            role=role, fetch_one=True
        )

        tasks_count = execute_query(
            'SELECT COUNT(*) as count FROM tasks',
            role=role, fetch_one=True
        )

        # Активные проекты
        active_projects = execute_query(
            "SELECT * FROM projects WHERE status = 'Активный' LIMIT 5",
            role=role, fetch_all=True
        )

        # Просроченные задачи (используем функцию БД)
        try:
            overdue_tasks = execute_function('get_overdue_tasks', role=role)
        except:
            overdue_tasks = []

        return render_template('index.html',
                               projects_count=projects_count['count'] if projects_count else 0,
                               clients_count=clients_count['count'] if clients_count else 0,
                               tasks_count=tasks_count['count'] if tasks_count else 0,
                               active_projects=active_projects or [],
                               overdue_tasks=overdue_tasks or [])

    except Exception as e:
        flash(f'Ошибка загрузки данных: {str(e)}', 'danger')
        return render_template('index.html',
                               projects_count=0, clients_count=0, tasks_count=0,
                               active_projects=[], overdue_tasks=[])


# ============================================
# КЛИЕНТЫ
# ============================================

@app.route('/clients')
@login_required
def clients():
    """Список всех клиентов"""
    try:
        role = get_current_role()
        clients_list = execute_query(
            'SELECT * FROM clients ORDER BY id_client',
            role=role, fetch_all=True
        )
        return render_template('clients.html', clients=clients_list or [])

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return render_template('clients.html', clients=[])


@app.route('/clients/create', methods=['POST'])
@login_required
def clients_create():
    """Создание нового клиента"""
    try:
        role = get_current_role()
        company_name = request.form.get('company_name')
        contact_person = request.form.get('contact_person')
        email = request.form.get('email')
        phone = request.form.get('phone')

        execute_query(
            '''INSERT INTO clients (company_name, contact_person, email, phone)
               VALUES (%s, %s, %s, %s)''',
            (company_name, contact_person, email, phone),
            role=role, fetch_all=False
        )

        flash('Клиент успешно создан!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('clients'))


@app.route('/clients/update/<int:id>', methods=['POST'])
@login_required
def clients_update(id):
    """Обновление клиента"""
    try:
        role = get_current_role()
        company_name = request.form.get('company_name')
        contact_person = request.form.get('contact_person')
        email = request.form.get('email')
        phone = request.form.get('phone')

        execute_query(
            '''UPDATE clients
               SET company_name=%s, contact_person=%s, email=%s, phone=%s
               WHERE id_client=%s''',
            (company_name, contact_person, email, phone, id),
            role=role, fetch_all=False
        )

        flash('Клиент успешно обновлен!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('clients'))


@app.route('/clients/delete/<int:id>', methods=['POST'])
@login_required
def clients_delete(id):
    """Удаление клиента"""
    try:
        role = get_current_role()
        execute_query(
            'DELETE FROM clients WHERE id_client=%s',
            (id,), role=role, fetch_all=False
        )
        flash('Клиент успешно удален!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('clients'))


# ============================================
# СОТРУДНИКИ
# ============================================

@app.route('/employees')
@login_required
def employees():
    """Список всех сотрудников"""
    try:
        role = get_current_role()
        employees_list = execute_query(
            'SELECT * FROM employees ORDER BY id_employee',
            role=role, fetch_all=True
        )
        return render_template('employees.html', employees=employees_list or [])

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return render_template('employees.html', employees=[])


@app.route('/employees/create', methods=['POST'])
@login_required
def employees_create():
    """Создание нового сотрудника"""
    try:
        role = get_current_role()
        full_name = request.form.get('full_name')
        position = request.form.get('position')
        email = request.form.get('email')
        phone = request.form.get('phone')
        hire_date = request.form.get('hire_date')

        execute_query(
            '''INSERT INTO employees (full_name, position, email, phone, hire_date)
               VALUES (%s, %s, %s, %s, %s)''',
            (full_name, position, email, phone, hire_date),
            role=role, fetch_all=False
        )

        flash('Сотрудник успешно создан!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('employees'))


@app.route('/employees/update/<int:id>', methods=['POST'])
@login_required
def employees_update(id):
    """Обновление сотрудника"""
    try:
        role = get_current_role()
        full_name = request.form.get('full_name')
        position = request.form.get('position')
        email = request.form.get('email')
        phone = request.form.get('phone')
        hire_date = request.form.get('hire_date')

        execute_query(
            '''UPDATE employees
               SET full_name=%s, position=%s, email=%s, phone=%s, hire_date=%s
               WHERE id_employee=%s''',
            (full_name, position, email, phone, hire_date, id),
            role=role, fetch_all=False
        )

        flash('Сотрудник успешно обновлен!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('employees'))


@app.route('/employees/delete/<int:id>', methods=['POST'])
@login_required
def employees_delete(id):
    """Удаление сотрудника"""
    try:
        role = get_current_role()
        execute_query(
            'DELETE FROM employees WHERE id_employee=%s',
            (id,), role=role, fetch_all=False
        )
        flash('Сотрудник успешно удален!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('employees'))


# ============================================
# ПРОЕКТЫ
# ============================================

@app.route('/projects')
@login_required
def projects():
    """Список всех проектов"""
    try:
        role = get_current_role()

        # Получаем проекты с информацией о клиенте
        projects_list = execute_query(
            '''SELECT p.*, c.company_name
               FROM projects p
               JOIN clients c ON p.id_client = c.id_client
               ORDER BY p.id_project''',
            role=role, fetch_all=True
        )

        # Получаем список клиентов для dropdown
        clients_list = execute_query(
            'SELECT * FROM clients ORDER BY company_name',
            role=role, fetch_all=True
        )

        # Получаем возможные статусы проекта
        statuses = get_enum_values('project_status_enum', role=role)

        return render_template('projects.html',
                               projects=projects_list or [],
                               clients=clients_list or [],
                               statuses=statuses or [])

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return render_template('projects.html', projects=[], clients=[], statuses=[])


@app.route('/projects/create', methods=['POST'])
def projects_create():
    """Создание нового проекта"""
    try:
        role = get_current_role()
        project_name = request.form.get('project_name')
        start_date = request.form.get('start_date')
        end_date = request.form.get('end_date') or None
        budget = request.form.get('budget')
        status = request.form.get('status')
        id_client = request.form.get('id_client')

        execute_query(
            '''INSERT INTO projects (project_name, start_date, end_date, budget, status, id_client)
               VALUES (%s, %s, %s, %s, %s, %s)''',
            (project_name, start_date, end_date, budget, status, id_client),
            role=role, fetch_all=False
        )

        flash('Проект успешно создан!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('projects'))


@app.route('/projects/update/<int:id>', methods=['POST'])
def projects_update(id):
    """Обновление проекта"""
    try:
        role = get_current_role()
        project_name = request.form.get('project_name')
        start_date = request.form.get('start_date')
        end_date = request.form.get('end_date') or None
        budget = request.form.get('budget')
        status = request.form.get('status')
        id_client = request.form.get('id_client')

        execute_query(
            '''UPDATE projects
               SET project_name=%s, start_date=%s, end_date=%s, budget=%s, status=%s, id_client=%s
               WHERE id_project=%s''',
            (project_name, start_date, end_date, budget, status, id_client, id),
            role=role, fetch_all=False
        )

        flash('Проект успешно обновлен!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('projects'))


@app.route('/projects/delete/<int:id>', methods=['POST'])
def projects_delete(id):
    """Удаление проекта"""
    try:
        role = get_current_role()
        execute_query(
            'DELETE FROM projects WHERE id_project=%s',
            (id,), role=role, fetch_all=False
        )
        flash('Проект успешно удален!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('projects'))


# ============================================
# НАЗНАЧЕНИЯ НА ПРОЕКТЫ
# ============================================

@app.route('/assignments')
def assignments():
    """Список всех назначений"""
    try:
        role = get_current_role()

        # Получаем назначения с информацией о сотруднике и проекте
        assignments_list = execute_query(
            '''SELECT pa.*, e.full_name, p.project_name
               FROM project_assignments pa
               JOIN employees e ON pa.id_employee = e.id_employee
               JOIN projects p ON pa.id_project = p.id_project
               ORDER BY pa.id_assignment''',
            role=role, fetch_all=True
        )

        # Получаем списки для dropdown
        employees_list = execute_query(
            'SELECT * FROM employees ORDER BY full_name',
            role=role, fetch_all=True
        )

        projects_list = execute_query(
            'SELECT * FROM projects ORDER BY project_name',
            role=role, fetch_all=True
        )

        # Получаем возможные роли в проекте
        project_roles = get_enum_values('project_role_enum', role=role)

        return render_template('assignments.html',
                               assignments=assignments_list or [],
                               employees=employees_list or [],
                               projects=projects_list or [],
                               project_roles=project_roles or [])

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return render_template('assignments.html', assignments=[], employees=[], projects=[], project_roles=[])


@app.route('/assignments/create', methods=['POST'])
def assignments_create():
    """Создание нового назначения"""
    try:
        role = get_current_role()
        id_employee = request.form.get('id_employee')
        id_project = request.form.get('id_project')
        project_role = request.form.get('project_role')
        start_date = request.form.get('start_date')
        end_date = request.form.get('end_date') or None

        execute_query(
            '''INSERT INTO project_assignments (id_employee, id_project, project_role, start_date, end_date)
               VALUES (%s, %s, %s, %s, %s)''',
            (id_employee, id_project, project_role, start_date, end_date),
            role=role, fetch_all=False
        )

        flash('Назначение успешно создано!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('assignments'))


@app.route('/assignments/update/<int:id>', methods=['POST'])
def assignments_update(id):
    """Обновление назначения"""
    try:
        role = get_current_role()
        id_employee = request.form.get('id_employee')
        id_project = request.form.get('id_project')
        project_role = request.form.get('project_role')
        start_date = request.form.get('start_date')
        end_date = request.form.get('end_date') or None

        execute_query(
            '''UPDATE project_assignments
               SET id_employee=%s, id_project=%s, project_role=%s, start_date=%s, end_date=%s
               WHERE id_assignment=%s''',
            (id_employee, id_project, project_role, start_date, end_date, id),
            role=role, fetch_all=False
        )

        flash('Назначение успешно обновлено!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('assignments'))


@app.route('/assignments/delete/<int:id>', methods=['POST'])
def assignments_delete(id):
    """Удаление назначения"""
    try:
        role = get_current_role()
        execute_query(
            'DELETE FROM project_assignments WHERE id_assignment=%s',
            (id,), role=role, fetch_all=False
        )
        flash('Назначение успешно удалено!', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('assignments'))


# ============================================
# ЗАДАЧИ
# ============================================

@app.route('/tasks')
def tasks():
    """Список всех задач"""
    try:
        role = get_current_role()

        # Получаем задачи с информацией о проекте и ответственном
        tasks_list = execute_query(
            '''SELECT t.*, p.project_name, e.full_name as responsible_name
               FROM tasks t
               JOIN projects p ON t.id_project = p.id_project
               LEFT JOIN employees e ON t.id_responsible = e.id_employee
               ORDER BY t.id_task''',
            role=role, fetch_all=True
        )

        # Получаем списки для dropdown
        projects_list = execute_query(
            'SELECT * FROM projects ORDER BY project_name',
            role=role, fetch_all=True
        )

        employees_list = execute_query(
            'SELECT * FROM employees ORDER BY full_name',
            role=role, fetch_all=True
        )

        # Получаем ENUM значения
        task_statuses = get_enum_values('task_status_enum', role=role)
        priorities = get_enum_values('priority_enum', role=role)

        return render_template('tasks.html',
                               tasks=tasks_list or [],
                               projects=projects_list or [],
                               employees=employees_list or [],
                               task_statuses=task_statuses or [],
                               priorities=priorities or [])

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return render_template('tasks.html', tasks=[], projects=[], employees=[], task_statuses=[], priorities=[])


@app.route('/tasks/create', methods=['POST'])
def tasks_create():
    """Создание новой задачи"""
    try:
        role = get_current_role()
        task_name = request.form.get('task_name')
        description = request.form.get('description')
        status = request.form.get('status')
        priority = request.form.get('priority')
        deadline = request.form.get('deadline')
        id_project = request.form.get('id_project')
        id_responsible = request.form.get('id_responsible') or None

        execute_query(
            '''INSERT INTO tasks (task_name, description, status, priority, deadline, id_project, id_responsible)
               VALUES (%s, %s, %s, %s, %s, %s, %s)''',
            (task_name, description, status, priority, deadline, id_project, id_responsible),
            role=role, fetch_all=False
        )

        flash('Задача успешно создана! (Триггер аудита записал действие)', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('tasks'))


@app.route('/tasks/update/<int:id>', methods=['POST'])
def tasks_update(id):
    """Обновление задачи"""
    try:
        role = get_current_role()

        # Получаем текущий статус для истории
        current_task = execute_query(
            'SELECT status, id_responsible FROM tasks WHERE id_task=%s',
            (id,), role=role, fetch_one=True
        )

        task_name = request.form.get('task_name')
        description = request.form.get('description')
        new_status = request.form.get('status')
        priority = request.form.get('priority')
        deadline = request.form.get('deadline')
        id_project = request.form.get('id_project')
        id_responsible = request.form.get('id_responsible') or None

        execute_query(
            '''UPDATE tasks
               SET task_name=%s, description=%s, status=%s, priority=%s, deadline=%s, id_project=%s, id_responsible=%s
               WHERE id_task=%s''',
            (task_name, description, new_status, priority, deadline, id_project, id_responsible, id),
            role=role, fetch_all=False
        )

        # Если статус изменился, добавляем в историю
        if current_task and current_task['status'] != new_status:
            # Получаем ID текущего сотрудника (для демо используем первого сотрудника)
            employee = execute_query(
                'SELECT id_employee FROM employees LIMIT 1',
                role=role, fetch_one=True
            )

            if employee:
                execute_query(
                    '''INSERT INTO task_history (id_task, previous_status, new_status, id_employee, comment)
                       VALUES (%s, %s, %s, %s, %s)''',
                    (id, current_task['status'], new_status, employee['id_employee'],
                     f'Статус изменен с "{current_task["status"]}" на "{new_status}"'),
                    role=role, fetch_all=False
                )

        flash('Задача успешно обновлена! (Триггер аудита записал действие)', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('tasks'))


@app.route('/tasks/delete/<int:id>', methods=['POST'])
def tasks_delete(id):
    """Удаление задачи"""
    try:
        role = get_current_role()
        execute_query(
            'DELETE FROM tasks WHERE id_task=%s',
            (id,), role=role, fetch_all=False
        )
        flash('Задача успешно удалена! (Триггер аудита записал действие)', 'success')

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')

    return redirect(url_for('tasks'))


# ============================================
# ИСТОРИЯ ИЗМЕНЕНИЙ ЗАДАЧ
# ============================================

@app.route('/task_history')
def task_history():
    """История изменений задач"""
    try:
        role = get_current_role()

        # Получаем историю с информацией о задаче и сотруднике
        history_list = execute_query(
            '''SELECT th.*, t.task_name, e.full_name as employee_name
               FROM task_history th
               JOIN tasks t ON th.id_task = t.id_task
               JOIN employees e ON th.id_employee = e.id_employee
               ORDER BY th.change_date DESC''',
            role=role, fetch_all=True
        )

        return render_template('task_history.html', history=history_list or [])

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return render_template('task_history.html', history=[])


# ============================================
# ЖУРНАЛ АУДИТА
# ============================================

@app.route('/audit_log')
def audit_log():
    """Журнал аудита действий"""
    try:
        role = get_current_role()

        # Получаем записи аудита
        audit_list = execute_query(
            '''SELECT * FROM security_audit_log
               ORDER BY action_timestamp DESC
               LIMIT 100''',
            role=role, fetch_all=True
        )

        return render_template('audit_log.html', audit=audit_list or [])

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return render_template('audit_log.html', audit=[])


# ============================================
# СТАТИСТИКА И ОТЧЕТЫ
# ============================================

@app.route('/statistics')
def statistics():
    """Статистика и отчеты"""
    try:
        role = get_current_role()

        # Получаем список проектов для выбора
        projects_list = execute_query(
            'SELECT * FROM projects ORDER BY project_name',
            role=role, fetch_all=True
        )

        # Получаем просроченные задачи
        try:
            overdue_tasks = execute_function('get_overdue_tasks', role=role)
        except:
            overdue_tasks = []

        return render_template('statistics.html',
                               projects=projects_list or [],
                               overdue_tasks=overdue_tasks or [],
                               project_stats=None)

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return render_template('statistics.html', projects=[], overdue_tasks=[], project_stats=None)


@app.route('/statistics/project/<int:id>')
def statistics_project(id):
    """Получить статистику по проекту"""
    try:
        role = get_current_role()

        # Вызываем функцию БД get_project_statistics
        stats = execute_function('get_project_statistics', (id,), role=role)

        # Получаем список проектов
        projects_list = execute_query(
            'SELECT * FROM projects ORDER BY project_name',
            role=role, fetch_all=True
        )

        # Получаем просроченные задачи
        try:
            overdue_tasks = execute_function('get_overdue_tasks', role=role)
        except:
            overdue_tasks = []

        return render_template('statistics.html',
                               projects=projects_list or [],
                               overdue_tasks=overdue_tasks or [],
                               project_stats=stats[0] if stats else None,
                               selected_project_id=id)

    except Exception as e:
        flash(f'Ошибка: {str(e)}', 'danger')
        return redirect(url_for('statistics'))


# ============================================
# ОБРАБОТКА ОШИБОК
# ============================================

@app.errorhandler(404)
def page_not_found(e):
    """Обработка ошибки 404"""
    return render_template('404.html'), 404


@app.errorhandler(500)
def internal_error(e):
    """Обработка ошибки 500"""
    return render_template('500.html'), 500


# ============================================
# ЗАПУСК ПРИЛОЖЕНИЯ
# ============================================

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
