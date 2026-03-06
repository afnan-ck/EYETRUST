import sys
from app import app
from extensions import db
from db_models import User
from sms_utils import normalize_phone_number

def make_admin(identifier):
    with app.app_context():
        user = None
        
        # Try finding by ID (if integer)
        if identifier.isdigit():
            user = User.query.get(int(identifier))
            
        # Try finding by Email
        if not user and '@' in identifier:
            user = User.query.filter_by(email=identifier).first()
            
        # Try finding by Phone
        if not user:
            # Try as raw number
            user = User.query.filter_by(phone_number=identifier).first()
            
            if not user:
                # Try adding +91 default if missing
                if not identifier.startswith('+'):
                    user = User.query.filter_by(phone_number='+91' + identifier).first()
                    
        if not user:
            print(f"Error: User not found with identifier '{identifier}'")
            return
            
        if user.is_admin:
            print(f"User '{user.display_name}' (ID: {user.id}) is ALREADY an admin.")
            return

        print(f"User Found: {user.display_name} (ID: {user.id})")
        print(f"Current Status - Admin: {user.is_admin}")
        
        confirm = input("Are you sure you want to make this user an ADMIN? (y/n): ")
        if confirm.lower() != 'y':
            print("Operation cancelled.")
            return
            
        user.is_admin = True
        db.session.commit()
        
        print(f"Success! User '{user.display_name}' is now an Admin.")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python make_admin.py <email_or_phone_or_user_id>")
        sys.exit(1)
        
    identifier = sys.argv[1]
    make_admin(identifier)
