import unittest
import json
from app import app
from moderator import ReviewModerator

class TestReviewModeration(unittest.TestCase):
    def setUp(self):
        self.app = app.test_client()
        self.app.testing = True
        self.api_key = 'testkey'

    def test_moderator_logic(self):
        mod = ReviewModerator()
        
        # Test short review
        res = mod.analyze("Too short")
        self.assertFalse(res['approved'])
        self.assertIn("Review is too short", res['feedback'][0])
        
        # Test spammy review
        res = mod.analyze("Gooooood product")
        self.assertFalse(res['approved'])
        # Check if any of the feedback messages contain the expected string
        self.assertTrue(any("Review contains repeated characters" in f for f in res['feedback']))
        
        # Test good review
        good_text = "This is a really great product and I enjoyed using it very much. Highly recommended!"
        res = mod.analyze(good_text)
        self.assertTrue(res['approved'])

    def test_submit_review_endpoint(self):
        # Test valid submission
        good_text = "This is a really great product and I enjoyed using it very much. Highly recommended!"
        response = self.app.post('/api/reviews', 
                                 headers={'X-API-KEY': self.api_key, 'Content-Type': 'application/json'},
                                 data=json.dumps({'text': good_text, 'user_id': 1}))
        self.assertEqual(response.status_code, 200)
        data = json.loads(response.data)
        self.assertEqual(data['status'], 'approved')

        # Test rejected submission
        response = self.app.post('/api/reviews', 
                                 headers={'X-API-KEY': self.api_key, 'Content-Type': 'application/json'},
                                 data=json.dumps({'text': "Bad", 'user_id': 1}))
        self.assertEqual(response.status_code, 400)
        data = json.loads(response.data)
        self.assertEqual(data['status'], 'rejected')

if __name__ == '__main__':
    unittest.main()
