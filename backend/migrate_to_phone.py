"""
Database Migration Script: Email to Phone Number Authentication

This script migrates the database schema from email-based to phone-based authentication.
Run this after updating the db_models.py file.

Usage:
    cd backend
    python migrate_to_phone.py
"""

import os
import sys

# Add the backend directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from app import app, db
from db_models import User, OtpCode


def run_migration():
    """Run the database migration for phone-based authentication"""
    
    with app.app_context():
        print("=" * 60)
        print("Phone-Based Authentication Migration")
        print("=" * 60)
        
        # Step 1: Check current state
        print("\n[Step 1] Checking current database state...")
        
        try:
            # Try to select existing users
            user_count = User.query.count()
            print(f"  - Found {user_count} existing users")
        except Exception as e:
            # Table might not exist or have different schema
            print(f"  - Error checking users: {e}")
            user_count = 0
        
        # Step 2: Create/Update tables
        print("\n[Step 2] Updating database schema...")
        
        try:
            # This will add new columns but won't drop existing ones
            db.create_all()
            print("  - Schema updated successfully")
        except Exception as e:
            print(f"  - Error updating schema: {e}")
            return False
        
        # Step 3: Handle existing users (if any)
        if user_count > 0:
            print(f"\n[Step 3] Migrating {user_count} existing users...")
            print("  - Existing email-based users will need to add a phone number")
            
            # Get users without phone numbers
            try:
                users_without_phone = User.query.filter(
                    (User.phone_number == None) | (User.phone_number == '')
                ).all()
                
                for user in users_without_phone:
                    # Generate a temporary placeholder phone number
                    # Users will be prompted to update on next login
                    placeholder = f"MIGRATE_{user.id}"
                    user.phone_number = placeholder
                    user.requires_phone_update = True
                    print(f"  - Marked user ID {user.id} ({user.email}) for phone update")
                
                db.session.commit()
                print(f"  - Marked {len(users_without_phone)} users for phone update")
                
            except Exception as e:
                print(f"  - Error during user migration: {e}")
                db.session.rollback()
        
        # Step 4: Clean up old OTP entries
        print("\n[Step 4] Cleaning up old OTP entries...")
        try:
            # Delete old OTPs that use email instead of phone_number
            # After schema change, these would be invalid anyway
            old_otp_count = OtpCode.query.filter(OtpCode.phone_number.like('MIGRATE_%')).count()
            if old_otp_count > 0:
                OtpCode.query.filter(OtpCode.phone_number.like('MIGRATE_%')).delete()
                db.session.commit()
                print(f"  - Cleaned up {old_otp_count} old OTP entries")
            else:
                print("  - No old OTP entries to clean up")
        except Exception as e:
            print(f"  - Error cleaning OTPs: {e}")
        
        print("\n" + "=" * 60)
        print("Migration completed!")
        print("=" * 60)
        print("\nNext steps:")
        print("1. Restart the backend server")
        print("2. Test registration with a phone number")
        print("3. Existing users will be prompted to add phone on login")
        
        return True


if __name__ == '__main__':
    success = run_migration()
    sys.exit(0 if success else 1)
