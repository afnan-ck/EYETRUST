from extensions import db
from app import app

statements = [
    "CREATE TABLE IF NOT EXISTS otp_codes (id INT PRIMARY KEY AUTO_INCREMENT, email VARCHAR(120) NOT NULL, code VARCHAR(6) NOT NULL, purpose VARCHAR(50) NOT NULL, created_at DOUBLE, expires_at DOUBLE NOT NULL, used BOOLEAN DEFAULT FALSE)",
    "ALTER TABLE users ADD COLUMN email_verified BOOLEAN DEFAULT FALSE",
]

with app.app_context():
    for stmt in statements:
        try:
            db.session.execute(db.text(stmt))
            db.session.commit()
            print(f"OK: {stmt[:60]}...")
        except Exception as e:
            print(f"SKIP: {e}")
            db.session.rollback()
            
print("Migration done.")
