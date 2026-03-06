"""
Alter existing database tables to add phone authentication columns.
Run this ONCE after updating db_models.py.
"""

import sys
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from app import app, db
from sqlalchemy import text


def alter_tables():
    with app.app_context():
        print("=" * 60)
        print("Adding Phone Authentication Columns")
        print("=" * 60)
        
        # Add phone_number to users
        try:
            db.session.execute(text('ALTER TABLE users ADD COLUMN phone_number VARCHAR(20)'))
            print("[OK] Added phone_number to users")
        except Exception as e:
            if 'Duplicate column' in str(e):
                print("[SKIP] phone_number already exists")
            else:
                print(f"[WARN] phone_number: {e}")
        
        # Add country_code to users
        try:
            db.session.execute(text("ALTER TABLE users ADD COLUMN country_code VARCHAR(5) DEFAULT '+91'"))
            print("[OK] Added country_code to users")
        except Exception as e:
            if 'Duplicate column' in str(e):
                print("[SKIP] country_code already exists")
            else:
                print(f"[WARN] country_code: {e}")
        
        # Add phone_verified to users
        try:
            db.session.execute(text('ALTER TABLE users ADD COLUMN phone_verified BOOLEAN DEFAULT FALSE'))
            print("[OK] Added phone_verified to users")
        except Exception as e:
            if 'Duplicate column' in str(e):
                print("[SKIP] phone_verified already exists")
            else:
                print(f"[WARN] phone_verified: {e}")
        
        # Add requires_phone_update to users
        try:
            db.session.execute(text('ALTER TABLE users ADD COLUMN requires_phone_update BOOLEAN DEFAULT FALSE'))
            print("[OK] Added requires_phone_update to users")
        except Exception as e:
            if 'Duplicate column' in str(e):
                print("[SKIP] requires_phone_update already exists")
            else:
                print(f"[WARN] requires_phone_update: {e}")
        
        # Make email nullable
        try:
            db.session.execute(text('ALTER TABLE users MODIFY email VARCHAR(120) NULL'))
            print("[OK] Made email nullable")
        except Exception as e:
            print(f"[WARN] email nullable: {e}")
        
        # OTP table - rename email to phone_number if email column exists
        try:
            # First check if email column exists in otp_codes
            result = db.session.execute(text("SHOW COLUMNS FROM otp_codes LIKE 'email'"))
            if result.fetchone():
                db.session.execute(text('ALTER TABLE otp_codes CHANGE email phone_number VARCHAR(20)'))
                print("[OK] Changed otp_codes.email to phone_number")
            else:
                print("[SKIP] otp_codes already has phone_number")
        except Exception as e:
            print(f"[WARN] otp_codes: {e}")
        
        db.session.commit()
        
        print("=" * 60)
        print("Database update complete!")
        print("=" * 60)


if __name__ == '__main__':
    alter_tables()
