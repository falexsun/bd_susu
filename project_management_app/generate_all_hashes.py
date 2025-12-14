from werkzeug.security import generate_password_hash

# Генерация хэшей для всех тестовых пользователей
password = "password123"

users = [
    ("admin", "Администратор"),
    ("manager", "Менеджер проектов"),
    ("employee1", "Сотрудник 1"),
    ("employee2", "Сотрудник 2"),
    ("client1", "Клиент 1"),
    ("client2", "Клиент 2")
]

print("-- Хэши паролей для тестовых пользователей (пароль: password123)\n")

for username, description in users:
    hash_value = generate_password_hash(password)
    print(f"-- {description} ({username}):")
    print(f"'{hash_value}',\n")
