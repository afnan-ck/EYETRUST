import os
from app import app
from sqlalchemy import text

def verify_connection():
    print("-" * 50)
    print("DATABASE CONNECTION VERIFICATION")
    print("-" * 50)
    
    # 1. Check Configuration
    db_url = app.config['SQLALCHEMY_DATABASE_URI']
    
    # Mask password for display
    if 'password' in db_url:
        safe_url = db_url.split('@')[1] # Host part
        protocol = db_url.split('://')[0]
        print(f"Target Database: {protocol}://<hidden_password>@{safe_url}")
    else:
        print(f"Target Database: {db_url}")

    # 2. Check Connection Type
    if 'mysql' in db_url:
        print("Type:          MySQL")
    elif 'sqlite' in db_url:
        print("Type:          SQLite (Local File)")
    else:
        print("Type:          Unknown")

    # 3. Test Actual Connection
    print("\nAttempting to connect...")
    try:
        with app.app_context():
            from extensions import db
            # Simple query to check connection
            db.session.execute(text('SELECT 1'))
            print("Status:        SUCCESS [OK]")
            print("Message:       Successfully connected to the database!")
    except Exception as e:
        print("Status:        FAILED [X]")
        print(f"Error:         {str(e)}")
        print("\nTroubleshooting Tips:")
        print("1. Check if your MySQL server is running.")
        print("2. Verify username/password in backend/.env file.")
        print("3. Ensure database 'affiliate_app' exists.")

    print("-" * 50)

if __name__ == '__main__':
    verify_connection()
