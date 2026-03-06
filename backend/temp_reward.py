
from app import app, db
from db_models import User, RewardTransaction
import sys

with app.app_context():
    user = User.query.get(7)
    if user:
        user.rewards_balance += 50.0
        trans = RewardTransaction(user_id=7, amount=50.0, description="Test Reward")
        db.session.add(trans)
        db.session.commit()
        print("Reward Added")
    else:
        print("User not found")
        sys.exit(1)
