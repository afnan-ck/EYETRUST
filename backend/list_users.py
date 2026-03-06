from app import app
from db_models import User

with app.app_context():
    users = User.query.all()
    if not users:
        print("No users found.")
    else:
        for u in users:
            print(f"ID: {u.id} | Email: {u.email} | Admin: {u.is_admin}")
