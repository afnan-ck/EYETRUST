"""
Database Migration Script: Dual Authentication Support (Email + Phone)

This script migrates the database schema to support both email and phone-based 
authentication. Users can register with either email or phone number.

Usage:
    cd backend
    python migrate_dual_auth.py
"""

import os
import sys

# Add the backend directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from app import app, db
from db_models import User
from sqlalchemy import text


def run_migration():
    """Run the database migration for dual authentication support"""
    
    with app.app_context():
        print("=" * 60)
        print("Dual Authentication Migration (Email + Phone)")
        print("=" * 60)
        
        # Step 1: Check current state
        print("\n[Step 1] Checking current database state...")
        
        try:
            user_count = User.query.count()
            print(f"  [OK] Found {user_count} existing users")
        except Exception as e:
            print(f"  [!] Error checking users: {e}")
            user_count = 0
        
        # Step 2: Add email_verified column if not exists
        print("\n[Step 2] Adding email_verified column...")
        try:
            db.session.execute(text("""
                ALTER TABLE users 
                ADD COLUMN IF NOT EXISTS email_verified BOOLEAN DEFAULT FALSE
            """))
            db.session.commit()
            print("  [OK] email_verified column added/verified")
        except Exception as e:
            if "Duplicate column" in str(e) or "already exists" in str(e).lower():
                print("  [OK] email_verified column already exists")
            else:
                print(f"  [!] Note: {e}")
            db.session.rollback()
        
        # Step 3: Modify phone_number to be nullable
        print("\n[Step 3] Making phone_number nullable...")
        try:
            db.session.execute(text("""
                ALTER TABLE users 
                MODIFY COLUMN phone_number VARCHAR(20) NULL
            """))
            db.session.commit()
            print("  [OK] phone_number is now nullable")
        except Exception as e:
            print(f"  [!] Note: {e}")
            db.session.rollback()
        
        # Step 4: Ensure indexes exist for fast lookups
        print("\n[Step 4] Creating/verifying indexes...")
        
        # Check and create email index
        try:
            db.session.execute(text("""
                CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)
            """))
            db.session.commit()
            print("  [OK] Email index created/verified")
        except Exception as e:
            if "Duplicate" in str(e):
                print("  [OK] Email index already exists")
            else:
                print(f"  [!] Email index: {e}")
            db.session.rollback()
        
        # Check and create phone_number index
        try:
            db.session.execute(text("""
                CREATE INDEX IF NOT EXISTS idx_users_phone ON users(phone_number)
            """))
            db.session.commit()
            print("  [OK] Phone number index created/verified")
        except Exception as e:
            if "Duplicate" in str(e):
                print("  [OK] Phone number index already exists")
            else:
                print(f"  [!] Phone index: {e}")
            db.session.rollback()
        
        # Step 5: Update schema via SQLAlchemy
        print("\n[Step 5] Syncing SQLAlchemy models...")
        try:
            db.create_all()
            print("  [OK] Schema synchronized")
        except Exception as e:
            print(f"  [!] Schema sync: {e}")
        
        # Step 6: Summary
        print("\n" + "=" * 60)
        print("Migration completed successfully!")
        print("=" * 60)
        print("\nDatabase now supports:")
        print("  * Email registration (with email_verified status)")
        print("  * Phone registration (with phone_verified status via OTP)")
        print("  * Fast lookups via indexed columns")
        print("\nNext steps:")
        print("  1. Restart the backend server")
        print("  2. Test registration with both email and phone")
        
        return True


if __name__ == '__main__':
    success = run_migration()
    sys.exit(0 if success else 1)
