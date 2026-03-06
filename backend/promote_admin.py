from app import app, db
from db_models import User

def promote_user():
    print("-" * 50)
    print(" ADMIN PROMOTION TOOL")
    print("-" * 50)
    
    email = input("Enter the email address of the user to promote: ").strip()
    
    if not email:
        print("Error: Email cannot be empty.")
        return

    with app.app_context():
        user = User.query.filter_by(email=email).first()
        
        if not user:
            print(f"❌ Error: User with email '{email}' not found.")
            print("Please ensure the user has registered in the app first.")
            return
            
        if user.is_admin:
            print(f"ℹ️  Info: User '{user.display_name}' is ALREADY an admin.")
        else:
            user.is_admin = True
            db.session.commit()
            print(f"✅ Success! User '{user.display_name}' has been promoted to Admin.")
            print("Please restart your Flutter app (or Log Out/Log In) to see the changes.")

if __name__ == "__main__":
    promote_user()
