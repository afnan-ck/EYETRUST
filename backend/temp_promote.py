
from app import app, db
from db_models import User
import sys

with app.app_context():
    user = User.query.filter_by(email="admin_verifier@example.com").first()
    if user:
        user.is_admin = True
        db.session.commit()
        print("Promoted")
    else:
        print("User not found")
        sys.exit(1)
