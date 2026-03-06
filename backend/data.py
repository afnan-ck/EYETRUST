from typing import Dict, List, Any

# App's default affiliate tag
APP_AFFILIATE_TAG = "eyetrust-21"

# In-memory mock user activity data
# Keys are user IDs, values are dicts with activity metrics and affiliate status
USER_DATA: Dict[int, Dict[str, Any]] = {
    1: {"upvotes": 15, "downvotes": 2, "purchase_verified": 1, "flags": 0, "is_affiliate_associate": True, "display_name": "John Doe", "bio": "Gadget enthusiast and tech reviewer.", "location": "San Francisco, CA", "credibility_score": 0.85, "profile_photo_url": ""},
    2: {"upvotes": 5, "downvotes": 5, "purchase_verified": 0, "flags": 1, "is_affiliate_associate": False, "display_name": "Jane Smith", "bio": "Just looking for good deals.", "location": "London, UK", "credibility_score": 0.50},
    3: {"upvotes": 20, "downvotes": 1, "purchase_verified": 1, "flags": 0, "is_affiliate_associate": True, "display_name": "Bob Wilson", "bio": "Professional photographer.", "location": "New York, NY", "credibility_score": 0.92},
    4: {"upvotes": 2, "downvotes": 8, "purchase_verified": 0, "flags": 2, "is_affiliate_associate": False, "display_name": "Alice Brown", "credibility_score": 0.30},
}

# In-memory mock reviews storage
# Key: review_id, Value: dict
REVIEWS: Dict[int, Dict[str, Any]] = {
    1: {
        'id': 1,
        'user_id': 1,
        'title': 'Great Wireless Earbuds!',
        'text': 'These earbuds have amazing sound quality and battery life. Highly recommended for the price.',
        'score': 0.95,
        'rating': 5.0,
        'product_name': 'SoundCore Liberty 4',
        'product_link': 'https://example.com/product/1',
        'affiliate_tag': 'eyetrust-21',
        'link_type': 'APP_REWARD',
        'timestamp': 1701320000,
        'helpful_count': 12,
        'not_helpful_count': 2,
        'comment_count': 5,
    },
    2: {
        'id': 2,
        'user_id': 3,
        'title': 'Decent but could be better',
        'text': 'The build quality is good, but the software is a bit buggy. Hope they fix it in updates.',
        'score': 0.75,
        'rating': 3.5,
        'product_name': 'Smart Watch X',
        'product_link': 'https://example.com/product/2',
        'affiliate_tag': 'user-tag-123',
        'link_type': 'USER_DIRECT',
        'timestamp': 1701310000,
        'helpful_count': 8,
        'not_helpful_count': 3,
        'comment_count': 2,
    },
    3: {
        'id': 3,
        'user_id': 2,
        'title': 'Do not buy this!',
        'text': 'Stopped working after 2 days. Customer support is non-existent. Avoid.',
        'score': 0.20,
        'rating': 1.0,
        'product_name': 'Cheap Toaster',
        'product_link': 'https://example.com/product/3',
        'affiliate_tag': 'eyetrust-21',
        'link_type': 'APP_REWARD',
        'timestamp': 1701300000,
        'helpful_count': 3,
        'not_helpful_count': 15,
        'comment_count': 8,
    },
    4: {
        'id': 4,
        'user_id': 2,
        'title': 'Perfect for reading',
        'text': 'The Kindle Paperwhite is lightweight and the screen is easy on the eyes. Battery lasts weeks.',
        'score': 0.90,
        'rating': 5.0,
        'product_name': 'Kindle Paperwhite',
        'product_link': 'https://www.amazon.com/dp/B08KTZ8249',
        'affiliate_tag': 'eyetrust-21',
        'link_type': 'APP_REWARD',
        'timestamp': 1701330000,
        'helpful_count': 5,
        'not_helpful_count': 0,
        'comment_count': 1,
    },
    5: {
        'id': 5,
        'user_id': 2,
        'title': 'Best productivity mouse',
        'text': 'The Logitech MX Master 3S is incredibly comfortable and the scroll wheel is magic. Worth every penny.',
        'score': 0.95,
        'rating': 5.0,
        'product_name': 'Logitech MX Master 3S',
        'product_link': 'https://www.amazon.com/dp/B09HM94VDS',
        'affiliate_tag': 'eyetrust-21',
        'link_type': 'APP_REWARD',
        'timestamp': 1701335000,
        'helpful_count': 8,
        'not_helpful_count': 1,
        'comment_count': 3,
    },
    6: {
        'id': 6,
        'user_id': 3,
        'title': 'Top tier noise cancellation',
        'text': 'Sony WH-1000XM5 headphones block out everything. Sound profile is bass-heavy but customizable.',
        'score': 0.88,
        'rating': 4.5,
        'product_name': 'Sony WH-1000XM5',
        'product_link': 'https://www.amazon.com/dp/B09XS7JWHH',
        'affiliate_tag': 'BOBW-99',
        'link_type': 'USER_DIRECT',
        'timestamp': 1701340000,
        'helpful_count': 15,
        'not_helpful_count': 2,
        'comment_count': 6,
    },
    7: {
        'id': 7,
        'user_id': 3,
        'title': 'Powerful but runs hot',
        'text': 'The Dell XPS 15 is a beast for video editing, but the fans get loud under load. Screen is gorgeous.',
        'score': 0.82,
        'rating': 4.0,
        'product_name': 'Dell XPS 15',
        'product_link': 'https://www.dell.com/en-us/shop/dell-laptops/xps-15-laptop',
        'affiliate_tag': 'BOBW-99',
        'link_type': 'USER_DIRECT',
        'timestamp': 1701345000,
        'helpful_count': 10,
        'not_helpful_count': 4,
        'comment_count': 2,
    },
    8: {
        'id': 8,
        'user_id': 1,
        'title': 'An incremental upgrade',
        'text': 'The iPhone 15 Pro is nice, but if you have the 14 Pro, you can skip this year. USB-C is the main draw.',
        'score': 0.85,
        'rating': 4.0,
        'product_name': 'iPhone 15 Pro',
        'product_link': 'https://www.apple.com/iphone-15-pro/',
        'affiliate_tag': 'JOHN-01',
        'link_type': 'USER_DIRECT',
        'timestamp': 1701350000,
        'helpful_count': 20,
        'not_helpful_count': 5,
        'comment_count': 12,
    }
}

# In-memory mock click logs
LINK_CLICKS: List[Dict[str, Any]] = []

# In-memory vote storage
# Key: (user_id, review_id), Value: vote_type ('HELPFUL' or 'NOT_HELPFUL')
REVIEW_VOTES: Dict[tuple, str] = {}

# In-memory comment storage
# Key: comment_id, Value: {review_id, user_id, text, timestamp}
REVIEW_COMMENTS: Dict[int, Dict[str, Any]] = {}

# In-memory saved reviews storage
# Key: (user_id, review_id), Value: timestamp (when saved)
SAVED_REVIEWS: Dict[tuple, float] = {}

# In-memory notifications storage
# List of dicts: {id, user_id, type, message, is_read, timestamp, related_id}
NOTIFICATIONS: List[Dict[str, Any]] = []
