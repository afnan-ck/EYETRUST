"""
One-time migration script to convert credibility scores from 0.0-1.0 scale to 0-100 scale
Run this script once after updating the db_models.py file.
"""

from extensions import db
from db_models import User
from app import app

def migrate_credibility_scores():
    with app.app_context():
        users = User.query.all()
        migrated_count = 0
        
        for user in users:
            old_score = user.credibility_score
            # If score is between 0 and 1 (float scale), convert to 0-100
            if old_score is not None and old_score <= 1.0:
                user.credibility_score = int(old_score * 100)
                migrated_count += 1
                print(f"User {user.id} ({user.display_name}): {old_score} -> {user.credibility_score}")
            elif old_score is None:
                user.credibility_score = 50  # Default for null scores
                migrated_count += 1
                print(f"User {user.id} ({user.display_name}): NULL -> 50")
        
        db.session.commit()
        print(f"\n✅ Successfully migrated {migrated_count} users out of {len(users)} total users")

if __name__ == '__main__':
    migrate_credibility_scores()
