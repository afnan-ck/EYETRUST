import unittest
import json
from app import app
from data import REVIEWS, LINK_CLICKS, APP_AFFILIATE_TAG

class TestAffiliateTracking(unittest.TestCase):
    def setUp(self):
        self.app = app.test_client()
        self.app.testing = True
        self.api_key = 'testkey'
        # Clear mock data
        REVIEWS.clear()
        LINK_CLICKS.clear()

    def test_non_affiliate_submission(self):
        # User 2 is NOT an associate
        data = {
            'text': 'Great product!',
            'user_id': 2,
            'product_link': 'http://example.com/product',
            'affiliate_tag': 'hacker-123' # Should be ignored
        }
        response = self.app.post('/api/reviews', 
                                 headers={'X-API-KEY': self.api_key, 'Content-Type': 'application/json'},
                                 data=json.dumps(data))
        self.assertEqual(response.status_code, 200)
        res_json = json.loads(response.data)
        self.assertEqual(res_json['link_type'], 'APP_REWARD')
        
        # Verify stored data
        review = REVIEWS[res_json['review_id']]
        self.assertEqual(review['affiliate_tag'], APP_AFFILIATE_TAG)

    def test_associate_submission(self):
        # User 1 IS an associate
        data = {
            'text': 'Great product!',
            'user_id': 1,
            'product_link': 'http://example.com/product',
            'affiliate_tag': 'my-tag-123' # Should be used
        }
        response = self.app.post('/api/reviews', 
                                 headers={'X-API-KEY': self.api_key, 'Content-Type': 'application/json'},
                                 data=json.dumps(data))
        self.assertEqual(response.status_code, 200)
        res_json = json.loads(response.data)
        self.assertEqual(res_json['link_type'], 'USER_DIRECT')
        
        # Verify stored data
        review = REVIEWS[res_json['review_id']]
        self.assertEqual(review['affiliate_tag'], 'my-tag-123')

    def test_redirect_endpoint(self):
        # Setup a review
        REVIEWS[1] = {
            'id': 1,
            'user_id': 2,
            'product_link': 'http://example.com/product',
            'affiliate_tag': APP_AFFILIATE_TAG,
            'link_type': 'APP_REWARD'
        }
        
        response = self.app.get('/api/reviews/redirect/1')
        self.assertEqual(response.status_code, 302)
        self.assertIn(f'tag={APP_AFFILIATE_TAG}', response.headers['Location'])
        
        # Verify click log
        self.assertEqual(len(LINK_CLICKS), 1)
        self.assertEqual(LINK_CLICKS[0]['review_id'], 1)
        self.assertEqual(LINK_CLICKS[0]['link_type'], 'APP_REWARD')

if __name__ == '__main__':
    unittest.main()
