from extensions import db
from app import app

statements = [
    "ALTER TABLE link_clicks ADD COLUMN reviewer_id INT NULL",
    "ALTER TABLE link_clicks ADD COLUMN is_user_affiliate BOOLEAN DEFAULT FALSE",
    "ALTER TABLE link_clicks ADD COLUMN processed BOOLEAN DEFAULT FALSE",
]

with app.app_context():
    for stmt in statements:
        try:
            db.session.execute(db.text(stmt))
            db.session.commit()
            print(f"OK: {stmt[:50]}...")
        except Exception as e:
            print(f"SKIP (may already exist): {e}")
            db.session.rollback()
            
print("Migration done.")
