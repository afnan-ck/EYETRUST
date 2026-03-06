from extensions import db
from sqlalchemy.orm import relationship
from datetime import datetime
import time

class User(db.Model):
    __tablename__ = 'users'

    id = db.Column(db.Integer, primary_key=True)
    phone_number = db.Column(db.String(20), unique=True, nullable=True, index=True)  # Optional for phone auth
    country_code = db.Column(db.String(5), default='+91')  # Default India
    email = db.Column(db.String(120), unique=True, nullable=True, index=True)  # Optional for email auth
    email_verified = db.Column(db.Boolean, default=False)  # Email verification status
    password_hash = db.Column(db.String(255), nullable=False)
    display_name = db.Column(db.String(100), nullable=False)
    bio = db.Column(db.String(255), default='')
    location = db.Column(db.String(100), default='')
    photo_url = db.Column(db.String(255))
    credibility_score = db.Column(db.Integer, default=50)  # Score out of 100, starts at 50
    is_affiliate_associate = db.Column(db.Boolean, default=False)
    is_admin = db.Column(db.Boolean, default=False)
    
    # Activity Stats
    upvotes = db.Column(db.Integer, default=0)
    downvotes = db.Column(db.Integer, default=0)
    purchase_verified = db.Column(db.Integer, default=0)
    flags = db.Column(db.Integer, default=0)
    phone_verified = db.Column(db.Boolean, default=False)  # OTP verification status
    requires_phone_update = db.Column(db.Boolean, default=False)  # For legacy email users
    
    # Rewards
    rewards_balance = db.Column(db.Float, default=0.0)
    
    # Affiliate Data
    affiliate_ids = db.Column(db.JSON, nullable=True)

    # Relationships
    reviews = relationship('Review', back_populates='author', cascade='all, delete-orphan')
    comments = relationship('Comment', back_populates='author', cascade='all, delete-orphan')
    comments = relationship('Comment', back_populates='author', cascade='all, delete-orphan')
    notifications = relationship('Notification', back_populates='user', cascade='all, delete-orphan')
    transactions = relationship('RewardTransaction', back_populates='user', cascade='all, delete-orphan')
    
    def to_dict(self):
        return {
            'id': self.id,
            'phone_number': self.phone_number,
            'country_code': self.country_code,
            'email': self.email,
            'display_name': self.display_name,
            'credibility_score': self.credibility_score,
            'is_affiliate_associate': self.is_affiliate_associate,
            'is_admin': self.is_admin,
            'bio': self.bio,
            'location': self.location,
            'photo_url': self.photo_url,
            'affiliate_ids': self.affiliate_ids,
            'rewards_balance': self.rewards_balance,
            'phone_verified': self.phone_verified,
            'email_verified': self.email_verified,
            'is_verified': self.phone_verified or self.email_verified  # Either verification counts
        }

class Review(db.Model):
    __tablename__ = 'reviews'

    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=False)
    title = db.Column(db.String(200))
    text = db.Column(db.Text, nullable=False)
    rating = db.Column(db.Float, default=5.0)
    score = db.Column(db.Float, default=0.0) # ML Credibility Score
    
    product_name = db.Column(db.String(200))
    product_link = db.Column(db.String(500))
    affiliate_tag = db.Column(db.String(100))
    link_type = db.Column(db.String(50)) # APP_REWARD or USER_DIRECT
    
    timestamp = db.Column(db.Float, default=time.time)
    
    # Stats
    helpful_count = db.Column(db.Integer, default=0)
    not_helpful_count = db.Column(db.Integer, default=0)
    # comment_count can be dynamic or cached. We'll cache it for simpler querying.
    comment_count = db.Column(db.Integer, default=0)

    # Media (Storing as JSON or comma-separated strings. JSON is better for MySQL 5.7+)
    # For now, we'll store as JSON in a Text field if using older MySQL, or JSON type.
    # SA handles JSON type well.
    media_urls = db.Column(db.JSON, default=list)
    media_types = db.Column(db.JSON, default=list)

    # Relationships
    author = relationship('User', back_populates='reviews')
    comments = relationship('Comment', back_populates='review', cascade='all, delete-orphan')

    def to_dict(self):
        return {
            'id': self.id,
            'user_id': self.user_id,
            'title': self.title,
            'text': self.text,
            'rating': self.rating,
            'score': self.score,
            'product_name': self.product_name,
            'product_link': self.product_link,
            'timestamp': self.timestamp,
            'helpful_count': self.helpful_count,
            'not_helpful_count': self.not_helpful_count,
            'comment_count': self.comment_count,
            'media_urls': self.media_urls,
            'media_types': self.media_types,
            'link_type': self.link_type,
            'author_name': self.author.display_name if self.author else 'Unknown',
            'author_credibility_score': self.author.credibility_score if self.author else 0.0
        }

class Comment(db.Model):
    __tablename__ = 'comments'

    id = db.Column(db.Integer, primary_key=True)
    review_id = db.Column(db.Integer, db.ForeignKey('reviews.id'), nullable=False)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=False)
    text = db.Column(db.Text, nullable=False)
    timestamp = db.Column(db.Float, default=time.time)

    # Relationships
    review = relationship('Review', back_populates='comments')
    author = relationship('User', back_populates='comments')

    def to_dict(self):
        return {
            'id': self.id,
            'review_id': self.review_id,
            'user_id': self.user_id,
            'text': self.text,
            'timestamp': self.timestamp,
            'author_name': self.author.display_name if self.author else 'Unknown',
            'author_photo_url': self.author.photo_url if self.author else None,
            'author_credibility_score': self.author.credibility_score if self.author else 0.0
        }

class SavedReview(db.Model):
    __tablename__ = 'saved_reviews'
    
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), primary_key=True)
    review_id = db.Column(db.Integer, db.ForeignKey('reviews.id'), primary_key=True)
    saved_at = db.Column(db.Float, default=time.time)

class ReviewVote(db.Model):
    __tablename__ = 'review_votes'
    
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), primary_key=True)
    review_id = db.Column(db.Integer, db.ForeignKey('reviews.id'), primary_key=True)
    vote_type = db.Column(db.String(20), nullable=False) # 'HELPFUL' or 'NOT_HELPFUL'

class Notification(db.Model):
    __tablename__ = 'notifications'
    
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=False)
    type = db.Column(db.String(50), nullable=False) # 'COMMENT', 'VOTE', etc.
    message = db.Column(db.String(255), nullable=False)
    is_read = db.Column(db.Boolean, default=False)
    timestamp = db.Column(db.Float, default=time.time)
    related_id = db.Column(db.Integer) # ID of the review or other entity
    
    user = relationship('User', back_populates='notifications')

    def to_dict(self):
        return {
            'id': self.id,
            'user_id': self.user_id,
            'type': self.type,
            'message': self.message,
            'is_read': self.is_read,
            'timestamp': self.timestamp,
            'related_id': self.related_id
        }

class LinkClick(db.Model):
    __tablename__ = 'link_clicks'
    
    id = db.Column(db.Integer, primary_key=True)
    review_id = db.Column(db.Integer, db.ForeignKey('reviews.id'), nullable=False)
    reviewer_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=True)  # The user who posted the review
    timestamp = db.Column(db.Float, default=time.time)
    ip = db.Column(db.String(45))  # IPv6 capable
    link_type = db.Column(db.String(50))  # e.g., 'amazon', 'flipkart'
    is_user_affiliate = db.Column(db.Boolean, default=False)  # True if user's own tag was used
    processed = db.Column(db.Boolean, default=False)  # True if earnings have been calculated

class RewardTransaction(db.Model):
    __tablename__ = 'reward_transactions'
    
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=False)
    amount = db.Column(db.Float, nullable=False) # Positive for earning, negative for payout
    description = db.Column(db.String(255), nullable=False)
    timestamp = db.Column(db.Float, default=time.time)
    
    user = relationship('User', back_populates='transactions')

    def to_dict(self):
        return {
            'id': self.id,
            'user_id': self.user_id,
            'amount': self.amount,
            'description': self.description,
            'timestamp': self.timestamp
        }

class OtpCode(db.Model):
    __tablename__ = 'otp_codes'
    
    id = db.Column(db.Integer, primary_key=True)
    phone_number = db.Column(db.String(20), nullable=False)  # Full phone with country code
    code = db.Column(db.String(6), nullable=False)
    purpose = db.Column(db.String(50), nullable=False)  # 'registration' or 'password_reset'
    created_at = db.Column(db.Float, default=time.time)
    expires_at = db.Column(db.Float, nullable=False)  # Unix timestamp
    used = db.Column(db.Boolean, default=False)

