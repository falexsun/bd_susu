from werkzeug.security import generate_password_hash

# Генерация хэшей для тестовых пользователей
password = "password123"
hash1 = generate_password_hash(password)
hash2 = generate_password_hash(password)

print("Хэш для admin:")
print(hash1)
print()
print("Хэш для manager:")
print(hash2)
