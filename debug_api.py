import requests
import time

BASE_URL = 'http://127.0.0.1:3001/api'
API_KEY = 'testkey'

def run_test():
    print("Starting Backend Logic Verification")
    
    # 1. Register/Login User A
    print("\n--- Step 1: Authentication ---")
    email = f"testuser_{int(time.time())}@example.com"
    password = "password123"
    
    # Register
    resp = requests.post(f"{BASE_URL}/auth/register", json={
        "email": email,
        "password": password,
        "display_name": "Test User"
    })
    if resp.status_code != 201:
        print(f"Registration failed: {resp.text}")
        return
    token = resp.json()['token']
    headers = {"Authorization": f"Bearer {token}", "X-API-KEY": API_KEY}
    print("User registered and logged in.")
    
    # 2. Submit Review
    print("\n--- Step 2: Submit Review ---")
    resp = requests.post(f"{BASE_URL}/reviews", headers=headers, json={
        "text": "This is a test review for debugging.",
        "product_link": "https://example.com/item",
        "rating": 5
    })
    if resp.status_code != 200:
        print(f"Post review failed: {resp.text}")
        return
    review_id = resp.json()['review_id']
    print(f"Review posted (ID: {review_id})")
    
    # 3. Submit Comment on own review
    print("\n--- Step 3: Submit Comment ---")
    resp = requests.post(f"{BASE_URL}/reviews/{review_id}/comment", headers=headers, json={
        "text": "Initial comment text."
    })
    if resp.status_code != 201:
        print(f"Post comment failed: {resp.text}")
        return
    comment_data = resp.json()
    comment_id = comment_data['id']
    print(f"Comment posted (ID: {comment_id})")
    
    # 4. Edit Comment
    print("\n--- Step 4: Edit Comment (PATCH) ---")
    resp = requests.patch(f"{BASE_URL}/comments/{comment_id}", headers=headers, json={
        "text": "Updated comment text."
    })
    print(f"Status Code: {resp.status_code}")
    print(f"Response: {resp.text}")
    if resp.status_code == 200 and resp.json()['text'] == "Updated comment text.":
        print("Comment edited successfully.")
    else:
        print("Comment edit failed.")
        
    # 5. Delete Comment
    print("\n--- Step 5: Delete Comment (DELETE) ---")
    resp = requests.delete(f"{BASE_URL}/comments/{comment_id}", headers=headers)
    print(f"Status Code: {resp.status_code}")
    if resp.status_code == 200:
        print("Comment deleted successfully.")
    else:
        print("Comment deletion failed.")

    # 6. Delete Review
    print("\n--- Step 6: Delete Review (DELETE) ---")
    resp = requests.delete(f"{BASE_URL}/reviews/{review_id}", headers=headers)
    print(f"Status Code: {resp.status_code}")
    if resp.status_code == 200:
        print("Review deleted successfully.")
    else:
        print("Review deletion failed.")

if __name__ == "__main__":
    try:
        run_test()
    except Exception as e:
        print(f"Test failed with exception: {e}")
