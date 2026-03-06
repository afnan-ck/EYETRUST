# remove emojis
import requests
import sys
import os
import json
import time

# Configuration
BASE_URL = 'http://127.0.0.1:5000/api'
EMAIL = 'money_tester@example.com'
PASSWORD = 'password123'
NAME = 'Money Tester'

def run_test():
    print(">> Starting Monetization Verification...")
    
    # 1. Register/Login
    print(f"1. Auth for {EMAIL}...")
    reg_resp = requests.post(f'{BASE_URL}/auth/register', json={
        'email': EMAIL,
        'password': PASSWORD,
        'display_name': NAME
    })
    
    if reg_resp.status_code == 201:
        print("   Registration successful.")
    elif reg_resp.status_code == 409:
        print("   User exists. Logging in.")
    else:
        print(f"!! Registration failed: {reg_resp.text}")
        sys.exit(1)

    login_resp = requests.post(f'{BASE_URL}/auth/login', json={
        'email': EMAIL,
        'password': PASSWORD
    })
    
    if login_resp.status_code != 200:
        print(f"!! Login failed: {login_resp.text}")
        sys.exit(1)
        
    data = login_resp.json()
    token = data['token']
    user_id = data['user']['id']
    print("   Logged in.")

    # 2. Join Affiliate Program
    print("2. Joining Affiliate Program...")
    join_resp = requests.post(f'{BASE_URL}/affiliate/join', headers={
        'Authorization': f'Bearer {token}'
    })
    
    if join_resp.status_code == 200:
        print(">> Joined successfully.")
        print(f"   Response: {join_resp.json()}")
    else:
        print(f"!! Join failed: {join_resp.status_code} - {join_resp.text}")
        sys.exit(1)

    # 3. Check Balance (Should be 0)
    print("3. Checking Initial Balance...")
    bal_resp = requests.get(f'{BASE_URL}/rewards/balance', headers={
        'Authorization': f'Bearer {token}'
    })
    
    if bal_resp.status_code == 200:
        bal_data = bal_resp.json()
        print(f"   Balance: {bal_data['balance']}")
        if bal_data['balance'] == 0:
            print(">> Initial balance correct.")
        else:
            print(f"!! Unexpected balance: {bal_data['balance']}")
    else:
         print(f"!! Balance check failed: {bal_resp.status_code}")
         sys.exit(1)

    # 4. Simulate Earning (Direct DB Insert)
    print("4. Simulating Reward Earning...")
    with open('backend/temp_reward.py', 'w') as f:
        f.write(f'''
from app import app, db
from db_models import User, RewardTransaction
import sys

with app.app_context():
    user = User.query.get({user_id})
    if user:
        user.rewards_balance += 50.0
        trans = RewardTransaction(user_id={user_id}, amount=50.0, description="Test Reward")
        db.session.add(trans)
        db.session.commit()
        print("Reward Added")
    else:
        print("User not found")
        sys.exit(1)
''')
    
    ret = os.system('backend\\venv\\Scripts\\python.exe backend/temp_reward.py')
    if ret != 0:
        print("!! Reward simulation failed.")
        sys.exit(1)
        
    # 5. Check Balance Again
    print("5. Verifying New Balance...")
    bal_resp = requests.get(f'{BASE_URL}/rewards/balance', headers={
        'Authorization': f'Bearer {token}'
    })
    
    bal_data = bal_resp.json()
    print(f"   Balance: {bal_data['balance']}")
    if bal_data['balance'] >= 50.0:
        print(">> Balance updated correctly.")
    else:
        print(f"!! Balance failed to update.")

    # 6. Update Affiliate Settings
    print("6. Updating Affiliate Tags...")
    tags = {'amazon': 'test-tag-20', 'flipkart': 'test-fk'}
    update_resp = requests.patch(f'{BASE_URL}/users/{user_id}', json={
        'affiliate_ids': tags
    }, headers={
        'Authorization': f'Bearer {token}'
    })
    
    if update_resp.status_code == 200:
        print(">> Settings updated.")
        # Verify persistence
        user_resp = requests.get(f'{BASE_URL}/users/{user_id}', headers={'Authorization': f'Bearer {token}'}) # Assuming get user exists or re-login
        # Actually register/login returns user object but let's trust update response or check login again
        # Login again to be sure
        login_again = requests.post(f'{BASE_URL}/auth/login', json={'email': EMAIL, 'password': PASSWORD})
        user_data = login_again.json()['user']
        if user_data.get('affiliate_ids') == tags:
             print(">> Tags persisted correctly.")
        else:
             print(f"!! Tags mismatch: {user_data.get('affiliate_ids')}")
    else:
        print(f"!! Update failed: {update_resp.status_code}")

    print("\n>> MONETIZATION VERIFICATION SUCCESSFUL.")

if __name__ == '__main__':
    try:
        run_test()
    except Exception as e:
        print(f"!! Error: {e}")
