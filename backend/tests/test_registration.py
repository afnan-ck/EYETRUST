import unittest
import json
from app import app, USER_DATA

class RegistrationEndpointTest(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()
        self.api_key = 'testkey'
        self.headers = {'X-API-KEY': self.api_key, 'Content-Type': 'application/json'}
        # Ensure a clean USER_DATA for each test
        USER_DATA.clear()
        USER_DATA[1] = {
            'email': 'existing@example.com',
            'password_hash': 'hashed',
            'upvotes': 0,
            'downvotes': 0,
            'purchase_verified': 0,
            'flags': 0,
            'is_affiliate_associate': False,
        }

    def test_successful_registration(self):
        payload = {'email': 'newuser@example.com', 'password': 'Secret123'}
        response = self.client.post('/api/auth/register', headers=self.headers, data=json.dumps(payload))
        self.assertEqual(response.status_code, 201)
        data = json.loads(response.data)
        self.assertIn('token', data)
        self.assertEqual(data['message'], 'User registered')

    def test_missing_fields(self):
        # Missing password
        payload = {'email': 'user@example.com'}
        response = self.client.post('/api/auth/register', headers=self.headers, data=json.dumps(payload))
        self.assertEqual(response.status_code, 400)
        # Missing email
        payload = {'password': 'Secret123'}
        response = self.client.post('/api/auth/register', headers=self.headers, data=json.dumps(payload))
        self.assertEqual(response.status_code, 400)

    def test_duplicate_user(self):
        payload = {'email': 'existing@example.com', 'password': 'Secret123'}
        response = self.client.post('/api/auth/register', headers=self.headers, data=json.dumps(payload))
        self.assertEqual(response.status_code, 409)

if __name__ == '__main__':
    unittest.main()
