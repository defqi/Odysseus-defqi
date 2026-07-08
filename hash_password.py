import bcrypt

password = b"123"  # password yang kamu inginkan
hashed = bcrypt.hashpw(password, bcrypt.gensalt())
print(hashed.decode('utf-8'))

