import unittest
import json
import sys
import os

# Add backend directory to path so we can import app
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from app import app, USER_DATA

class TestRegistration(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()
        # Clean up USER_DATA before each test to ensure isolation
        self.original_user_data = USER_DATA.copy()
        USER_DATA.clear()

    def tearDown(self):
        # Restore USER_DATA
        USER_DATA.clear()
        USER_DATA.update(self.original_user_data)

    def test_successful_registration(self):
        print("\nTesting Successful Registration...")
        payload = {
            'email': 'newuser@example.com',
            'password': 'securePassword123',
            'display_name': 'New User'
        }
        response = self.client.post('/api/auth/register', 
                                  data=json.dumps(payload), 
                                  headers={'Content-Type': 'application/json'})
        
        self.assertEqual(response.status_code, 201)
        data = json.loads(response.data)
        self.assertIn('token', data)
        self.assertEqual(data['message'], 'User registered')
        
        # Verify user in database
        user_found = False
        for user in USER_DATA.values():
            if user['email'] == 'newuser@example.com':
                user_found = True
                self.assertNotEqual(user['password_hash'], 'securePassword123') # Should be hashed
                break
        self.assertTrue(user_found, "User should be added to USER_DATA")

    def test_missing_fields(self):
        print("\nTesting Missing Fields...")
        # Missing password
        payload = {'email': 'incomplete@example.com'}
        response = self.client.post('/api/auth/register', 
                                  data=json.dumps(payload), 
                                  headers={'Content-Type': 'application/json'})
        self.assertEqual(response.status_code, 400)
        
        # Missing email
        payload = {'password': 'password123'}
        response = self.client.post('/api/auth/register', 
                                  data=json.dumps(payload), 
                                  headers={'Content-Type': 'application/json'})
        self.assertEqual(response.status_code, 400)

    def test_duplicate_user(self):
        print("\nTesting Duplicate User...")
        # Add a user first
        USER_DATA[999] = {
            'email': 'existing@example.com',
            'password_hash': 'hash',
            'display_name': 'Existing',
            'upvotes': 0, 'downvotes': 0, 'purchase_verified': 0, 'flags': 0, 'is_affiliate_associate': False
        }
        
        payload = {
            'email': 'existing@example.com',
            'password': 'newpassword'
        }
        response = self.client.post('/api/auth/register', 
                                  data=json.dumps(payload), 
                                  headers={'Content-Type': 'application/json'})
        
        self.assertEqual(response.status_code, 409)

if __name__ == '__main__':
    unittest.main()
