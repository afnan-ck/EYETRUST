import time
from app import app
from extensions import db
from db_models import User, Review, Comment, SavedReview
from data import USER_DATA, REVIEWS, REVIEW_COMMENTS, SAVED_REVIEWS

def seed_data():
    with app.app_context():
        print("Creating database tables...")
        db.create_all()
        
        # Check if data exists
        if User.query.first():
            print("Data already exists. Skipping seed.")
            return

        print("Seeding Users...")
        for uid, u_data in USER_DATA.items():
            user = User(
                id=uid, # Force ID to match mock
                email=u_data.get('email', f'user{uid}@example.com'),
                password_hash=u_data.get('password_hash', 'mockhash'), # In real app, these should be hashed
                display_name=u_data.get('display_name'),
                bio=u_data.get('bio', ''),
                location=u_data.get('location', ''),
                photo_url=u_data.get('profile_photo_url'),
                credibility_score=u_data.get('credibility_score', 0.0),
                is_affiliate_associate=u_data.get('is_affiliate_associate', False),
                upvotes=u_data.get('upvotes', 0),
                downvotes=u_data.get('downvotes', 0),
                purchase_verified=u_data.get('purchase_verified', 0),
                flags=u_data.get('flags', 0)
            )
            # If mock data didn't have email/hash, add dummies
            if not user.email: user.email = f"user{uid}@example.com"
            if not user.password_hash: user.password_hash = "$2b$12$MockHashForTestingpurposesOnly" # Invalid hash but non-empty
            
            db.session.add(user)
        
        db.session.commit()
        
        print("Seeding Reviews...")
        for rid, r_data in REVIEWS.items():
            review = Review(
                id=rid,
                user_id=r_data['user_id'],
                title=r_data.get('title'),
                text=r_data['text'],
                rating=r_data.get('rating', 5.0),
                score=r_data.get('score', 0.0),
                product_name=r_data.get('product_name'),
                product_link=r_data.get('product_link'),
                affiliate_tag=r_data.get('affiliate_tag'),
                link_type=r_data.get('link_type'),
                timestamp=r_data.get('timestamp', time.time()),
                helpful_count=r_data.get('helpful_count', 0),
                not_helpful_count=r_data.get('not_helpful_count', 0),
                comment_count=r_data.get('comment_count', 0)
            )
            db.session.add(review)
            
        db.session.commit()
        
        print("Seeding Comments...")
        for cid, c_data in REVIEW_COMMENTS.items():
            comment = Comment(
                id=cid,
                review_id=c_data['review_id'],
                user_id=c_data['user_id'],
                text=c_data['text'],
                timestamp=c_data.get('timestamp', time.time())
            )
            db.session.add(comment)
            
        db.session.commit()
        print("Seeding Complete!")

if __name__ == '__main__':
    seed_data()
