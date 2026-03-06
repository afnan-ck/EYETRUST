import unittest
import json
from app import app

class CredibilityEndpointTest(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()
        self.api_key = 'testkey'
        self.headers = {'X-API-KEY': self.api_key}

    def test_successful_score(self):
        response = self.client.get('/api/users/1/credibility', headers=self.headers)
        self.assertEqual(response.status_code, 200)
        data = json.loads(response.data)
        self.assertIn('score', data)
        self.assertIsInstance(data['score'], float)

    def test_missing_api_key(self):
        response = self.client.get('/api/users/1/credibility')
        self.assertEqual(response.status_code, 401)

    def test_user_not_found(self):
        response = self.client.get('/api/users/999/credibility', headers=self.headers)
        self.assertEqual(response.status_code, 404)

if __name__ == '__main__':
    unittest.main()
