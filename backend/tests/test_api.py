import unittest
import json
from app import app

class TestCredibilityAPI(unittest.TestCase):
    def setUp(self):
        self.app = app.test_client()
        self.app.testing = True
        self.api_key = 'testkey'  # Default key in app.py

    def test_get_credibility_valid_user(self):
        # User 1 exists in dummy data
        response = self.app.get('/api/users/1/credibility', headers={'X-API-KEY': self.api_key})
        self.assertEqual(response.status_code, 200)
        data = json.loads(response.data)
        self.assertIn('score', data)
        self.assertIsInstance(data['score'], float)

    def test_get_credibility_invalid_user(self):
        # User 999 does not exist
        response = self.app.get('/api/users/999/credibility', headers={'X-API-KEY': self.api_key})
        self.assertEqual(response.status_code, 404)

    def test_unauthorized_access(self):
        # No API key
        response = self.app.get('/api/users/1/credibility')
        self.assertEqual(response.status_code, 401)

        # Wrong API key
        response = self.app.get('/api/users/1/credibility', headers={'X-API-KEY': 'wrongkey'})
        self.assertEqual(response.status_code, 401)

if __name__ == '__main__':
    unittest.main()
