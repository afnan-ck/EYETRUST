# Verification for Credibility-Based Earnings
import requests
import sys

BASE_URL = 'http://127.0.0.1:5000/api'
EMAIL = 'earnings_tester@example.com'
PASSWORD = 'password123'
NAME = 'Earnings Tester'

def run_test():
    print(">> Starting Earnings Verification...")
    
    # 1. Register/Login
    print("1. Auth...")
    reg_resp = requests.post(f'{BASE_URL}/auth/register', json={
        'email': EMAIL,
        'password': PASSWORD,
        'display_name': NAME
    })
    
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
    print(f"   Logged in as user {user_id}")

    # 2. Create a test review
    print("2. Creating test review...")
    review_resp = requests.post(f'{BASE_URL}/reviews', 
        headers={'Authorization': f'Bearer {token}', 'Content-Type': 'application/json'},
        json={
            'product_name': 'Test Product',
            'content': 'Great product for testing earnings!',
            'rating': 5
        })
    
    if review_resp.status_code not in [200, 201]:
        print(f"!! Review creation failed: {review_resp.status_code} - {review_resp.text}")
        # Try to get an existing review
        reviews = requests.get(f'{BASE_URL}/reviews').json()
        if reviews:
            review_id = reviews[0]['id']
            print(f"   Using existing review {review_id}")
        else:
            print("!! No reviews available")
            sys.exit(1)
    else:
        review_id = review_resp.json().get('id') or review_resp.json().get('review', {}).get('id')
        print(f"   Created review {review_id}")

    # 3. Simulate link clicks (using EyeTrust default link)
    print("3. Simulating link clicks...")
    for i in range(20):  # 20 clicks, expect ~1 conversion at 5%
        click_resp = requests.post(f'{BASE_URL}/reviews/{review_id}/click', json={
            'is_user_affiliate': False,  # EyeTrust link
            'link_type': 'amazon'
        })
        if click_resp.status_code != 200:
            print(f"   Click {i+1} failed: {click_resp.status_code}")
    print("   20 clicks recorded")

    # 4. Get admin token (promote test user)
    print("4. Promoting to admin for earnings trigger...")
    # Direct DB update for testing
    import os
    promo_code = f'''
from app import app, db
from db_models import User
with app.app_context():
    u = User.query.filter_by(email="{EMAIL}").first()
    if u:
        u.is_admin = True
        u.credibility_score = 0.85  # Set above average credibility
        db.session.commit()
        print("Promoted")
'''
    with open('backend/temp_promo.py', 'w') as f:
        f.write(promo_code)
    
    os.system('backend\\venv\\Scripts\\python.exe backend/temp_promo.py')
    
    # Re-login to get admin token
    login_resp = requests.post(f'{BASE_URL}/auth/login', json={
        'email': EMAIL,
        'password': PASSWORD
    })
    token = login_resp.json()['token']

    # 5. Trigger earnings calculation
    print("5. Triggering earnings calculation...")
    earnings_resp = requests.post(f'{BASE_URL}/admin/trigger-earnings', headers={
        'Authorization': f'Bearer {token}'
    })
    
    if earnings_resp.status_code == 200:
        result = earnings_resp.json()
        print(f"   Processed: {result['processed_clicks']} clicks")
        print(f"   Conversions: {result['conversions']}")
        print(f"   Rewards: ${result['total_rewards_distributed']}")
    else:
        print(f"!! Earnings trigger failed: {earnings_resp.status_code} - {earnings_resp.text}")

    # 6. Check balance
    print("6. Checking rewards balance...")
    bal_resp = requests.get(f'{BASE_URL}/rewards/balance', headers={
        'Authorization': f'Bearer {token}'
    })
    
    if bal_resp.status_code == 200:
        bal = bal_resp.json()
        print(f"   Balance: ${bal['balance']}")
        print(f"   Transactions: {len(bal['transactions'])}")
    else:
        print(f"!! Balance check failed: {bal_resp.status_code}")

    print("\n>> VERIFICATION COMPLETE!")

if __name__ == '__main__':
    try:
        run_test()
    except Exception as e:
        print(f"!! Error: {e}")
        import traceback
        traceback.print_exc()
