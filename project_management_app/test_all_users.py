"""
Скрипт для тестирования аутентификации всех пользователей
Проверяет, что все учетные данные работают корректно
"""

from auth import verify_user

# Список всех тестовых пользователей
test_users = [
    ("admin", "password123", "Администратор"),
    ("manager", "password123", "Менеджер проектов"),
    ("employee1", "password123", "Сотрудник 1"),
    ("employee2", "password123", "Сотрудник 2"),
    ("client1", "password123", "Клиент 1"),
    ("client2", "password123", "Клиент 2"),
]

print("=" * 70)
print("ТЕСТИРОВАНИЕ АУТЕНТИФИКАЦИИ ПОЛЬЗОВАТЕЛЕЙ")
print("=" * 70)
print()

success_count = 0
fail_count = 0

for username, password, description in test_users:
    print(f"Проверка: {description} ({username})...", end=" ")
    
    user = verify_user(username, password)
    
    if user:
        print(f"✓ OK - Роль: {user['role']}")
        success_count += 1
    else:
        print("✗ ОШИБКА")
        fail_count += 1

print()
print("=" * 70)
print(f"РЕЗУЛЬТАТ: Успешно {success_count} из {len(test_users)}")
if fail_count > 0:
    print(f"ВНИМАНИЕ: {fail_count} пользователей не прошли проверку!")
else:
    print("Все пользователи успешно аутентифицированы! ✓")
print("=" * 70)
