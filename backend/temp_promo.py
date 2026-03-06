
from app import app, db
from db_models import User
with app.app_context():
    u = User.query.filter_by(email="earnings_tester@example.com").first()
    if u:
        u.is_admin = True
        u.credibility_score = 0.85  # Set above average credibility
        db.session.commit()
        print("Promoted")
