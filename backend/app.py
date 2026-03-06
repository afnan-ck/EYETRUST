import os
import time
from datetime import datetime, timezone
import json
from flask import Flask, request, jsonify, abort, redirect, send_from_directory
from werkzeug.utils import secure_filename
from flask_cors import CORS
from flask_migrate import Migrate
import bcrypt
import jwt
from dotenv import load_dotenv

load_dotenv()


# Extensions and Models
from extensions import db
from db_models import User, Review, Comment, SavedReview, ReviewVote, Notification, LinkClick, RewardTransaction
from model import CredibilityModel
from moderator import ReviewModerator

# Configuration
API_KEY = os.getenv('API_KEY', 'testkey')
JWT_SECRET = os.getenv('JWT_SECRET', 'secret')
DATABASE_URL = os.getenv('DATABASE_URL', 'sqlite:///app.db') # Default to SQLite if no MySQL URL provided
APP_AFFILIATE_TAG = "eyetrust-21"

app = Flask(__name__)
app.config['UPLOAD_FOLDER'] = 'static/uploads'
app.config['SQLALCHEMY_DATABASE_URI'] = DATABASE_URL
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)

# Initialize Extensions
db.init_app(app)
migrate = Migrate(app, db)
CORS(app, resources={
    r"/api/*": {
        "origins": "*",
        "methods": ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
        "allow_headers": ["Content-Type", "Authorization", "X-API-KEY"]
    },
    r"/static/*": {
        "origins": "*",
        "methods": ["GET", "OPTIONS"],
        "allow_headers": ["Content-Type"]
    }
})

model = CredibilityModel()

# ============================================================================
# ERROR HANDLERS
# ============================================================================
@app.errorhandler(400)
def bad_request(e):
    return jsonify({'message': str(e.description) if e.description else 'Bad Request'}), 400

@app.errorhandler(401)
def unauthorized(e):
    return jsonify({'message': str(e.description) if e.description else 'Unauthorized'}), 401

@app.errorhandler(403)
def forbidden(e):
    return jsonify({'message': str(e.description) if e.description else 'Forbidden'}), 403

@app.errorhandler(404)
def not_found(e):
    return jsonify({'message': str(e.description) if e.description else 'Not Found'}), 404

@app.errorhandler(409)
def conflict(e):
    return jsonify({'message': str(e.description) if e.description else 'Conflict'}), 409

@app.errorhandler(500)
def internal_error(e):
    return jsonify({'message': 'Internal Server Error'}), 500

@app.errorhandler(405)
def method_not_allowed(e):
    return jsonify({'message': 'Method Not Allowed'}), 405

# ============================================================================
# UTILS
# ============================================================================
def authorize():
    key = request.headers.get('X-API-KEY')
    if key != API_KEY:
        abort(401)

def verify_jwt():
    """Extract and verify JWT token from Authorization header"""
    auth_header = request.headers.get('Authorization')
    if not auth_header or not auth_header.startswith('Bearer '):
        abort(401, description='Missing or invalid authorization header')
    
    token = auth_header.split(' ')[1]
    try:
        payload = jwt.decode(token, JWT_SECRET, algorithms=['HS256'])
        return payload['user_id']
    except:
        abort(401, description='Invalid or expired token')

# ============================================================================
# AUTH ENDPOINTS
# ============================================================================
from sms_utils import generate_otp, send_otp_sms, format_phone_number, normalize_phone_number
from db_models import OtpCode

@app.route('/api/auth/register', methods=['POST'])
def register_user():
    data = request.get_json()
    if not data:
        abort(400, description='Missing JSON body')
    
    # Get identifier - can be email or phone
    email = data.get('email')
    phone_number = data.get('phone_number')
    identifier = data.get('identifier')  # Unified field
    country_code = data.get('country_code', '+91')
    password = data.get('password')
    display_name = data.get('display_name', 'User')
    
    # Auto-detect identifier type
    if identifier:
        if '@' in identifier:
            email = identifier
        else:
            phone_number = identifier
    
    if not password:
        abort(400, description='Password is required')
    
    if not email and not phone_number:
        abort(400, description='Email or phone number is required')
    
    # Hash password
    hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
    
    # EMAIL REGISTRATION FLOW
    if email:
        # Check if email already exists
        existing_user = User.query.filter_by(email=email).first()
        if existing_user:
            abort(409, description='User already exists with this email')
        
        # Create user immediately (unverified)
        new_user = User(
            email=email,
            password_hash=hashed,
            display_name=display_name,
            email_verified=False,
            upvotes=0,
            downvotes=0,
            purchase_verified=0,
            flags=0,
            is_affiliate_associate=False,
            credibility_score=50  # Start at 50/100
        )
        
        db.session.add(new_user)
        db.session.commit()
        
        # Generate verification code (for dev mode, print to console)
        import secrets
        verification_code = secrets.token_urlsafe(32)
        
        print("\n" + "=" * 60)
        print("[EMAIL] VERIFICATION CODE (DEV MODE)")
        print("=" * 60)
        print(f"Email: {email}")
        print(f"Verification Link: http://localhost:5000/api/auth/verify-email?token={verification_code}&email={email}")
        print("=" * 60 + "\n")
        
        # Generate JWT token for immediate login
        token = jwt.encode({
            'user_id': new_user.id, 
            'email': email,
            'is_admin': new_user.is_admin
        }, JWT_SECRET, algorithm='HS256')
        
        return jsonify({
            'message': 'Account created. Please verify your email.',
            'token': token,
            'requires_verification': False,  # Can login immediately
            'email_verified': False,  # But not verified yet
            'user': new_user.to_dict()
        }), 201
    
    # PHONE REGISTRATION FLOW (OTP)
    else:
        full_phone = format_phone_number(country_code, phone_number)
        
        existing_user = User.query.filter_by(phone_number=full_phone).first()
        if existing_user:
            abort(409, description='User already exists with this phone number')
        
        # Generate and send OTP
        otp_code = generate_otp()
        expires_at = time.time() + 3600  # 60 minutes for development
        
        # Store OTP
        otp_entry = OtpCode(
            phone_number=full_phone,
            code=otp_code,
            purpose='registration',
            expires_at=expires_at
        )
        db.session.add(otp_entry)
        db.session.commit()
        
        # Send OTP via SMS (prints to console in dev mode)
        send_otp_sms(country_code, phone_number, otp_code, 'registration')
        
        return jsonify({
            'message': 'OTP sent to your phone',
            'phone_number': full_phone,
            'country_code': country_code,
            'password_hash': hashed,
            'display_name': display_name,
            'requires_verification': True,
            'dev_otp': otp_code  # DEV MODE: OTP code for testing (remove in production)
        }), 200

@app.route('/api/auth/verify-otp', methods=['POST'])
def verify_otp():
    """Verify OTP and complete registration or password reset"""
    data = request.get_json()
    if not data:
        abort(400, description='Missing JSON body')
    
    phone_number = data.get('phone_number')
    otp_code = data.get('otp')
    purpose = data.get('purpose', 'registration')
    
    if not phone_number or not otp_code:
        abort(400, description='Phone number and OTP are required')
    
    # DEBUG: Log the request
    current_time = time.time()
    current_utc = datetime.now(timezone.utc)
    print(f"\n{'='*60}")
    print(f"[OTP VERIFY] Request received")
    print(f"  Phone: {phone_number}")
    print(f"  OTP Code: {otp_code}")
    print(f"  Purpose: {purpose}")
    print(f"  Current Unix Time: {current_time}")
    print(f"  Current UTC: {current_utc}")
    print(f"{'='*60}")
    
    # Find the OTP entry - look for ANY matching code first
    otp_entry = OtpCode.query.filter_by(
        phone_number=phone_number,
        code=otp_code,
        purpose=purpose
    ).order_by(OtpCode.created_at.desc()).first()
    
    if not otp_entry:
        print(f"[OTP VERIFY] ERROR: No OTP entry found for this phone/code/purpose")
        # List all OTPs for debug
        all_otps = OtpCode.query.filter_by(phone_number=phone_number).all()
        print(f"[OTP VERIFY] All OTPs for {phone_number}:")
        for o in all_otps:
            print(f"  - Code: {o.code}, Purpose: {o.purpose}, Used: {o.used}, Expires: {o.expires_at}")
        abort(400, description='Invalid OTP code')
    
    # DEBUG: Show time comparison
    time_remaining = otp_entry.expires_at - current_time
    print(f"\n[OTP VERIFY] Found OTP entry:")
    print(f"  OTP Code: {otp_entry.code}")
    print(f"  Created at: {otp_entry.created_at}")
    print(f"  Expires at: {otp_entry.expires_at}")
    print(f"  Current time: {current_time}")
    print(f"  Time remaining: {time_remaining:.1f} seconds ({time_remaining/60:.1f} minutes)")
    print(f"  Already used: {otp_entry.used}")
    
    # Check if already used
    if otp_entry.used:
        print(f"[OTP VERIFY] ERROR: OTP already used!")
        abort(400, description='OTP has already been used')
    
    # Check expiration - DEV MODE: Be lenient (allow extra 5 min buffer)
    if current_time > otp_entry.expires_at + 300:  # 5 min buffer for dev
        print(f"[OTP VERIFY] ERROR: OTP expired!")
        print(f"  Expired {abs(time_remaining)/60:.1f} minutes ago")
        abort(400, description=f'OTP has expired ({abs(time_remaining)/60:.0f} min ago)')
    
    # Mark OTP as used
    otp_entry.used = True
    print(f"[OTP VERIFY] SUCCESS: OTP verified, marking as used")
    
    if purpose == 'registration':
        # Complete registration
        password_hash = data.get('password_hash')
        display_name = data.get('display_name', 'User')
        country_code = data.get('country_code', '+91')
        
        if not password_hash:
            abort(400, description='Password hash required')
        
        new_user = User(
            phone_number=phone_number,
            country_code=country_code,
            password_hash=password_hash,
            display_name=display_name,
            phone_verified=True,
            upvotes=0,
            downvotes=0,
            purchase_verified=0,
            flags=0,
            is_affiliate_associate=False,
            credibility_score=50  # Start at 50/100
        )
        
        db.session.add(new_user)
        db.session.commit()
        
        print(f"[OTP VERIFY] New user created: ID={new_user.id}")
        
        token = jwt.encode({'user_id': new_user.id, 'phone_number': phone_number}, JWT_SECRET, algorithm='HS256')
        return jsonify({
            'message': 'Registration complete',
            'token': token,
            'user': new_user.to_dict()
        }), 201
    
    elif purpose == 'password_reset':
        # Return success, client will then call reset-password endpoint
        db.session.commit()
        return jsonify({
            'message': 'OTP verified',
            'phone_number': phone_number,
            'verified': True
        }), 200
    
    db.session.commit()
    return jsonify({'message': 'OTP verified'}), 200

@app.route('/api/auth/resend-otp', methods=['POST'])
def resend_otp():
    """Resend OTP for registration or password reset"""
    data = request.get_json()
    phone_number = data.get('phone_number')
    country_code = data.get('country_code', '+91')
    purpose = data.get('purpose', 'registration')
    
    if not phone_number:
        abort(400, description='Phone number is required')
    
    # Normalize phone if needed
    if not phone_number.startswith('+'):
        phone_number = format_phone_number(country_code, phone_number)
    
    # DELETE ALL OLD OTPs for this phone number and purpose
    OtpCode.query.filter_by(
        phone_number=phone_number,
        purpose=purpose
    ).delete()
    db.session.commit()
    
    # Generate brand new OTP with fresh expiration (30 min for dev)
    otp_code = generate_otp()
    expires_at = time.time() + 1800  # 30 minutes for development
    
    otp_entry = OtpCode(
        phone_number=phone_number,
        code=otp_code,
        purpose=purpose,
        expires_at=expires_at
    )
    db.session.add(otp_entry)
    db.session.commit()
    
    # Send OTP via SMS
    send_otp_sms(country_code, phone_number.replace(country_code, ''), otp_code, purpose)
    
    print(f"\n[RESEND OTP] New code {otp_code} for {phone_number} (expires in 30 min)\n")
    
    return jsonify({
        'message': 'New OTP sent successfully',
        'dev_otp': otp_code  # DEV MODE: OTP code for testing (remove in production)
    }), 200

@app.route('/api/auth/forgot-password', methods=['POST'])
def forgot_password():
    """Initiate password reset - send OTP to email or phone"""
    data = request.get_json()
    if not data:
        abort(400, description='Missing JSON body')
    
    identifier = data.get('identifier')
    email = data.get('email')
    phone_number = data.get('phone_number')
    country_code = data.get('country_code', '+91')
    
    # Auto-detect identifier type
    if identifier:
        if '@' in identifier:
            email = identifier
        else:
            phone_number = identifier
    
    if not email and not phone_number:
        abort(400, description='Email or phone number is required')
    
    user = None
    lookup_identifier = None
    
    # Find user by email
    if email:
        user = User.query.filter_by(email=email).first()
        lookup_identifier = email
    
    # Find user by phone
    if not user and phone_number:
        normalized_phone = normalize_phone_number(phone_number, country_code)
        user = User.query.filter_by(phone_number=normalized_phone).first()
        if not user:
            # Try legacy format
            user = User.query.filter_by(phone_number='+' + normalized_phone).first()
        lookup_identifier = normalized_phone
    
    if not user:
        abort(404, description='No account found with this email or phone number')
    
    # Generate OTP
    otp_code = generate_otp()
    expires_at = time.time() + 1800  # 30 minutes
    
    # Delete old reset OTPs for this identifier
    if user.phone_number:
        OtpCode.query.filter_by(phone_number=user.phone_number, purpose='password_reset').delete()
    if user.email:
        OtpCode.query.filter_by(phone_number=user.email, purpose='password_reset').delete()
    db.session.commit()
    
    # Store OTP (use phone_number field for both email and phone)
    otp_entry = OtpCode(
        phone_number=lookup_identifier,
        code=otp_code,
        purpose='password_reset',
        expires_at=expires_at
    )
    db.session.add(otp_entry)
    db.session.commit()
    
    # Send OTP (print to console in dev mode)
    if email:
        print(f"\n{'='*60}")
        print(f"[PASSWORD RESET] OTP Code (DEV MODE)")
        print(f"{'='*60}")
        print(f"Email: {email}")
        print(f"OTP Code: {otp_code}")
        print(f"Valid for: 30 minutes")
        print(f"{'='*60}\n")
    else:
        send_otp_sms(country_code, phone_number, otp_code, 'password_reset')
    
    return jsonify({
        'message': 'Password reset code sent',
        'identifier': lookup_identifier,
        'identifier_type': 'email' if email else 'phone',
        'dev_otp': otp_code  # DEV MODE: OTP for testing (remove in production)
    }), 200


@app.route('/api/auth/reset-password', methods=['POST'])
def reset_password():
    """Complete password reset - verify OTP and update password"""
    data = request.get_json()
    if not data:
        abort(400, description='Missing JSON body')
    
    identifier = data.get('identifier')
    otp_code = data.get('otp')
    new_password = data.get('new_password')
    
    if not identifier or not otp_code or not new_password:
        abort(400, description='Identifier, OTP, and new password are required')
    
    # Validate password strength
    if len(new_password) < 6:
        abort(400, description='Password must be at least 6 characters')
    
    # Find valid OTP
    otp_entry = OtpCode.query.filter_by(
        phone_number=identifier,
        code=otp_code,
        purpose='password_reset'
    ).order_by(OtpCode.created_at.desc()).first()
    
    if not otp_entry:
        abort(400, description='Invalid reset code')
    
    if otp_entry.used:
        abort(400, description='This reset code has already been used')
    
    if time.time() > otp_entry.expires_at:
        abort(400, description='Reset code has expired')
    
    # Find user
    user = None
    if '@' in identifier:
        user = User.query.filter_by(email=identifier).first()
    else:
        user = User.query.filter_by(phone_number=identifier).first()
        if not user:
            user = User.query.filter_by(phone_number=normalize_phone_number(identifier)).first()
    
    if not user:
        abort(404, description='User not found')
    
    # Hash new password using bcrypt (same as registration)
    hashed_password = bcrypt.hashpw(new_password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
    
    # Update password
    user.password_hash = hashed_password
    otp_entry.used = True
    db.session.commit()
    
    print(f"\n[PASSWORD RESET] Successfully updated password for user ID={user.id}\n")
    
    return jsonify({
        'message': 'Password updated successfully',
    }), 200

@app.route('/api/auth/login', methods=['POST'])
def login_user():
    data = request.get_json()
    if not data:
        abort(400, description='Missing JSON body')
    
    # Get identifier - can be email, phone, or unified identifier
    email = data.get('email')
    phone_number = data.get('phone_number')
    identifier = data.get('identifier')  # Unified field
    country_code = data.get('country_code', '+91')
    password = data.get('password')
    
    # Auto-detect identifier type from unified field
    if identifier:
        if '@' in identifier:
            email = identifier
        else:
            phone_number = identifier
    
    if not password:
        abort(400, description='Password is required')
    
    if not email and not phone_number:
        abort(400, description='Email or phone number is required')
    
    # DEBUG: Log what we're searching for
    print(f"\n{'='*60}")
    print(f"[LOGIN] Attempt received")
    print(f"  Email: {email}")
    print(f"  Phone: {phone_number}")
    print(f"  Password: {password[:3]}***" if password else None)  # Partial for security
    print(f"  Country Code: {country_code}")
    print(f"{'='*60}")
    
    user = None
    
    # Try email lookup first
    if email:
        user = User.query.filter_by(email=email).first()
        print(f"[LOGIN] Email lookup: {'FOUND' if user else 'NOT FOUND'}")
    
    # Try phone lookup with multiple formats
    if not user and phone_number:
        # Normalize the input phone number
        normalized_phone = normalize_phone_number(phone_number, country_code)
        formatted_phone = format_phone_number(country_code, phone_number)
        
        # Handle legacy ++91 format (database bug)
        double_plus_phone = '+' + normalized_phone if normalized_phone.startswith('+') else normalized_phone
        
        print(f"[LOGIN] Phone lookup:")
        print(f"  Original: {phone_number}")
        print(f"  Normalized: {normalized_phone}")
        print(f"  Formatted: {formatted_phone}")
        print(f"  Double-plus (legacy): {double_plus_phone}")
        
        # Try multiple phone formats (order matters)
        phone_variants = [
            normalized_phone,                    # +919876543210
            formatted_phone,                     # +919876543210 
            double_plus_phone,                   # ++919876543210 (legacy bug format)
            phone_number,                        # Raw input
            phone_number.replace(' ', '').replace('-', '').replace('(', '').replace(')', ''),  # Cleaned
        ]
        # Remove duplicates while preserving order
        phone_variants = list(dict.fromkeys([p for p in phone_variants if p]))
        
        print(f"  Trying variants: {phone_variants}")
        
        for variant in phone_variants:
            user = User.query.filter_by(phone_number=variant).first()
            if user:
                print(f"  FOUND with variant: {variant}")
                break
        
        if not user:
            # Debug: Show what phones exist
            all_phone_users = User.query.filter(User.phone_number.isnot(None)).all()
            print(f"[LOGIN] All users with phones:")
            for u in all_phone_users[:5]:  # Show first 5
                print(f"  - ID={u.id}: {u.phone_number}")

    
    if not user:
        abort(401, description='Invalid credentials')
    
    # Verify password
    stored_hash = user.password_hash
    password_valid = False
    
    if stored_hash == password:
        password_valid = True
    else:
        try:
            if bcrypt.checkpw(password.encode('utf-8'), stored_hash.encode('utf-8')):
                password_valid = True
        except ValueError:
            pass
    
    if not password_valid:
        abort(401, description='Invalid credentials')
    
    # Generate token with appropriate identifier
    token_payload = {
        'user_id': user.id,
        'is_admin': user.is_admin
    }
    if user.email:
        token_payload['email'] = user.email
    if user.phone_number:
        token_payload['phone_number'] = user.phone_number
        
    token = jwt.encode(token_payload, JWT_SECRET, algorithm='HS256')
    
    return jsonify({
        'message': 'Login successful', 
        'token': token,
        'user': {
            'id': user.id,
            'email': user.email,
            'phone_number': user.phone_number,
            'country_code': user.country_code,
            'display_name': user.display_name,
            'is_admin': user.is_admin,
            'phone_verified': user.phone_verified,
            'email_verified': user.email_verified,
            'is_verified': user.phone_verified or user.email_verified
        }
    }), 200






# ============================================================================
# USER ENDPOINTS
# ============================================================================
@app.route('/api/users/<int:user_id>', methods=['GET'])
def get_user_profile(user_id):
    user = User.query.get(user_id)
    if not user:
        abort(404, description='User not found')
    
    # Calculate review count dynamically
    review_count = Review.query.filter_by(user_id=user_id).count()
    
    # Calculate helpful votes
    # Optimization: This could be slow. Consider caching or a counter column.
    reviews = Review.query.filter_by(user_id=user_id).all()
    total_helpful = sum(r.helpful_count for r in reviews)

    return jsonify({
        'id': user.id,
        'display_name': user.display_name,
        'email': user.email,
        'photo_url': user.photo_url,
        'credibility_score': user.credibility_score,
        'is_affiliate_associate': user.is_affiliate_associate,
        'review_count': review_count,
        'bio': user.bio,
        'location': user.location,
        'total_helpful_votes': total_helpful
    })

@app.route('/api/users/<int:user_id>', methods=['PATCH'])
def update_user_profile(user_id):
    current_user_id = verify_jwt()
    
    if current_user_id != user_id:
        abort(403, description='You can only edit your own profile')
        
    user = User.query.get(user_id)
    if not user:
        abort(404, description='User not found')
        
    data = request.get_json()
    if not data:
        abort(400, description='Missing JSON body')
        
    if 'display_name' in data:
        user.display_name = data['display_name']
        
    if 'email' in data:
        new_email = data['email']
        existing = User.query.filter_by(email=new_email).first()
        if existing and existing.id != user_id:
            abort(409, description='Email already in use')
        user.email = new_email
        
    if 'photo_url' in data:
        user.photo_url = data['photo_url']
        
    if 'password' in data:
        hashed = bcrypt.hashpw(data['password'].encode('utf-8'), bcrypt.gensalt())
        user.password_hash = hashed.decode('utf-8')
        
    if 'bio' in data:
        user.bio = data['bio'][:250]
        
    if 'location' in data:
        user.location = data['location']

    if 'affiliate_ids' in data:
        user.affiliate_ids = data['affiliate_ids']
        
    db.session.commit()
    
    return jsonify({
        'message': 'Profile updated successfully',
        'user': {
            'id': user_id,
            'display_name': user.display_name,
            'email': user.email,
            'photo_url': user.photo_url
        }
    })

@app.route('/api/users/<int:user_id>/photo', methods=['POST'])
def upload_profile_photo(user_id):
    """Upload a profile photo for a user"""
    current_user_id = verify_jwt()
    
    if current_user_id != user_id:
        abort(403, description='You can only upload your own profile photo')
    
    user = User.query.get(user_id)
    if not user:
        abort(404, description='User not found')
    
    if 'file' not in request.files:
        abort(400, description='No file provided')
    
    file = request.files['file']
    if file.filename == '':
        abort(400, description='No file selected')
    
    # Check file type
    allowed_extensions = {'png', 'jpg', 'jpeg', 'gif', 'webp'}
    filename = secure_filename(file.filename)
    ext = filename.rsplit('.', 1)[1].lower() if '.' in filename else ''
    
    if ext not in allowed_extensions:
        abort(400, description=f'File type not allowed. Allowed: {", ".join(allowed_extensions)}')
    
    # Generate unique filename
    import time as time_module
    unique_filename = f"profile_{user_id}_{int(time_module.time())}.{ext}"
    filepath = os.path.join(app.config['UPLOAD_FOLDER'], unique_filename)
    
    # Save file
    file.save(filepath)
    
    # Generate URL (use localhost for web, will be dynamic for mobile)
    photo_url = f"http://localhost:5000/static/uploads/{unique_filename}"
    
    # Update user's photo_url
    user.photo_url = photo_url
    db.session.commit()
    
    print(f"[PROFILE PHOTO] Uploaded for user {user_id}: {photo_url}")
    
    return jsonify({
        'success': True,
        'photo_url': photo_url,
        'message': 'Profile photo uploaded successfully'
    })

@app.route('/api/users/<int:user_id>/credibility', methods=['GET'])
def get_credibility(user_id):
    authorize()
    user = User.query.get(user_id)
    if not user:
        abort(404)
        
    score = model.predict(
        user.upvotes,
        user.downvotes,
        user.purchase_verified,
        user.flags
    )
    return jsonify({'score': score})

@app.route('/api/users/<int:user_id>/reviews', methods=['GET'])
def get_user_reviews(user_id):
    """Get all reviews posted by a specific user"""
    user = User.query.get(user_id)
    if not user:
        abort(404, description='User not found')
    
    reviews = Review.query.filter_by(user_id=user_id).order_by(Review.timestamp.desc()).all()
    
    results = []
    for r in reviews:
        author = r.author
        results.append({
            'id': r.id,
            'title': r.title or 'Review',
            'text': r.text,
            'score': r.score,
            'author_name': author.display_name if author else 'Unknown',
            'author_id': r.user_id,
            'author_credibility_score': author.credibility_score if author else None,
            'rating': r.rating,
            'product_name': r.product_name or 'Product',
            'timestamp': r.timestamp,
            'helpful_count': r.helpful_count,
            'not_helpful_count': r.not_helpful_count,
            'comment_count': len(r.comments) if r.comments else 0,
            'media_urls': [_rewrite_media_url(u, request.host_url) for u in (r.media_urls or [])],
            'media_types': r.media_types or [],
            'product_link': r.product_link,
            'affiliate_tag': r.affiliate_tag,
            'link_type': r.link_type
        })
    
    return jsonify(results)


@app.route('/api/search', methods=['GET'])
def unified_search():
    """
    Search for users and review posts only (NO comments).
    Reviews are searched by product_name, product_link, and text.
    Users are searched by display_name.
    Returns full review data to display as review cards in feed.
    """
    query_str = request.args.get('q', '').strip()
    if not query_str:
        return jsonify({'users_results': [], 'review_results': []})
    
    search_term = f"%{query_str}%"
    
    # Users search - search by display_name only
    users = User.query.filter(User.display_name.ilike(search_term)).all()
    users_results = [{
        'id': u.id,
        'display_name': u.display_name,
        'credibility_score': u.credibility_score,
        'photo_url': u.photo_url,
        'bio': u.bio
    } for u in users]
    
    # Reviews search - search by product_name, product_link, and text
    # Return FULL review data so frontend can display as review cards
    reviews = Review.query.filter(
        (Review.product_name.ilike(search_term)) | 
        (Review.product_link.ilike(search_term)) |
        (Review.text.ilike(search_term)) |
        (Review.title.ilike(search_term))
    ).order_by(Review.timestamp.desc()).all()
    
    review_results = [{
        'id': r.id,
        'title': r.title,
        'text': r.text,
        'product_name': r.product_name,
        'rating': r.rating,
        'author_id': r.user_id,
        'author_name': r.author.display_name if r.author else 'Unknown',
        'author_credibility_score': r.author.credibility_score if r.author else 0.0,
        'timestamp': int(r.timestamp) if r.timestamp else 0,
        'helpful_count': r.helpful_count or 0,
        'not_helpful_count': r.not_helpful_count or 0,
        'comment_count': r.comment_count or 0,
        'media_urls': [_rewrite_media_url(u, request.host_url) for u in (r.media_urls or [])],
        'media_types': r.media_types if r.media_types else [],
        'product_link': r.product_link,
        'affiliate_tag': r.affiliate_tag,
        'link_type': r.link_type
    } for r in reviews]

    return jsonify({'users_results': users_results, 'review_results': review_results})

# ============================================================================
# REVIEW ENDPOINTS
# ============================================================================

def admin_required(f):
    from functools import wraps
    @wraps(f)
    def decorated_function(*args, **kwargs):
        user_id = verify_jwt()
        user = User.query.get(user_id)
        if not user or not user.is_admin:
            abort(403, description="Admin privileges required")
        return f(*args, **kwargs)
    return decorated_function

@app.route('/api/admin/dashboard', methods=['GET'])
@admin_required
def admin_dashboard():
    total_users = User.query.count()
    total_reviews = Review.query.count()
    flagged_reviews_count = Review.query.filter(Review.score < 0.3).count() # Logic: Low score = flagged
    
    # Calculate total earnings distributed
    total_earnings = db.session.query(db.func.sum(RewardTransaction.amount)).filter(
        RewardTransaction.amount > 0
    ).scalar() or 0.0
    
    return jsonify({
        'total_users': total_users,
        'total_reviews': total_reviews,
        'flagged_reviews': flagged_reviews_count,
        'total_earnings': round(total_earnings, 2)
    })

@app.route('/api/admin/flagged', methods=['GET'])
@admin_required
def get_flagged_reviews():
    # Fetch reviews with low credibility score (simulating flags)
    flagged = Review.query.filter(Review.score < 0.5).order_by(Review.timestamp.desc()).limit(20).all()
    
    results = []
    for r in flagged:
        results.append({
            'review_id': r.id,
            'title': r.title,
            'text': r.text,
            'score': r.score,
            'author': r.author.display_name,
            'timestamp': r.timestamp
        })
        
    return jsonify(results)

@app.route('/api/admin/reviews/<int:review_id>', methods=['DELETE'])
@admin_required
def admin_delete_review(review_id):
    review = Review.query.get(review_id)
    if not review:
        abort(404)
        
    db.session.delete(review)
    db.session.commit()
    return jsonify({'message': 'Review deleted by admin'})

@app.route('/api/admin/users', methods=['GET'])
@admin_required
def get_all_users():
    page = request.args.get('page', 1, type=int)
    limit = request.args.get('limit', 20, type=int)
    search = request.args.get('search', '').strip()
    
    query = User.query
    
    if search:
        query = query.filter(
            (User.email.ilike(f'%{search}%')) | 
            (User.display_name.ilike(f'%{search}%'))
        )
        
    pagination = query.order_by(User.id.desc()).paginate(page=page, per_page=limit, error_out=False)
    
    results = []
    for u in pagination.items:
        results.append({
            'id': u.id,
            'email': u.email,
            'display_name': u.display_name,
            'is_admin': u.is_admin,
            'photo_url': u.photo_url,
            'credibility_score': u.credibility_score
        })
        
    return jsonify({
        'users': results,
        'total': pagination.total,
        'pages': pagination.pages,
        'current_page': page
    })

@app.route('/api/admin/users/<int:user_id>', methods=['DELETE'])
@admin_required
def admin_delete_user(user_id):
    user = User.query.get(user_id)
    if not user:
        abort(404, description="User not found")
        
    if user.is_admin:
        abort(403, description="Cannot delete another admin account")
        
    db.session.delete(user)
    db.session.commit()
    
    return jsonify({'message': 'User deleted successfully'})

@app.route('/api/admin/migrate-credibility', methods=['POST'])
@admin_required
def migrate_credibility_scores():
    """One-time migration to convert credibility scores from 0.0-1.0 to 0-100 scale"""
    users = User.query.all()
    migrated_count = 0
    
    for user in users:
        old_score = user.credibility_score
        # If score is between 0 and 1 (float scale), convert to 0-100
        if old_score is not None and old_score <= 1.0:
            user.credibility_score = int(old_score * 100)
            migrated_count += 1
        elif old_score is None:
            user.credibility_score = 50  # Default for null scores
            migrated_count += 1
    
    db.session.commit()
    return jsonify({
        'message': f'Successfully migrated {migrated_count} users',
        'total_users': len(users)
    })


# -------------------------------------------------------------------
# Affiliate & Rewards Endpoints
# -------------------------------------------------------------------

@app.route('/api/affiliate/join', methods=['POST'])
def join_affiliate_program():
    user_id = verify_jwt()
    user = User.query.get(user_id)
    if not user:
        abort(404)
        
    user.is_affiliate_associate = True
    db.session.commit()
    
    return jsonify({'message': 'Welcome to the Affiliate Program!', 'is_affiliate_associate': True})

@app.route('/api/rewards/balance', methods=['GET'])
def get_rewards_balance():
    user_id = verify_jwt()
    user = User.query.get(user_id)
    if not user:
        abort(404)
        
    # Get recent transactions
    # Using transactions relationship. sort by timestamp desc
    transactions = RewardTransaction.query.filter_by(user_id=user_id).order_by(RewardTransaction.timestamp.desc()).limit(50).all()
    
    return jsonify({
        'balance': user.rewards_balance,
        'transactions': [t.to_dict() for t in transactions]
    })

# Record a link click (called when user clicks "Shop Now" button)
@app.route('/api/reviews/<int:review_id>/click', methods=['POST'])
def record_link_click(review_id):
    review = Review.query.get(review_id)
    if not review:
        abort(404, description="Review not found")
    
    data = request.get_json() or {}
    is_user_affiliate = data.get('is_user_affiliate', False)
    link_type = data.get('link_type', 'unknown')
    
    click = LinkClick(
        review_id=review_id,
        reviewer_id=review.user_id,
        ip=request.remote_addr,
        link_type=link_type,
        is_user_affiliate=is_user_affiliate,
        processed=False
    )
    db.session.add(click)
    db.session.commit()
    
    return jsonify({'message': 'Click recorded', 'click_id': click.id})

# Admin endpoint to trigger earnings calculation
@app.route('/api/admin/trigger-earnings', methods=['POST'])
@admin_required
def trigger_earnings_calculation():
    import random
    
    BASE_REWARD = 0.50  # Base reward per simulated conversion
    CONVERSION_RATE = 0.05  # 5% of clicks become conversions
    
    # Get unprocessed clicks that used EyeTrust's link (not user's own tag)
    clicks = LinkClick.query.filter_by(is_user_affiliate=False, processed=False).all()
    
    total_processed = 0
    total_conversions = 0
    total_rewards = 0.0
    
    for click in clicks:
        click.processed = True
        total_processed += 1
        
        # Simulate conversion
        if random.random() < CONVERSION_RATE:
            total_conversions += 1
            
            # Get reviewer's credibility score
            reviewer = User.query.get(click.reviewer_id) if click.reviewer_id else None
            if reviewer:
                credibility = reviewer.credibility_score or 0.5
                multiplier = credibility * 2  # 0.0 to 2.0x
                reward = BASE_REWARD * multiplier
                
                # Add reward
                reviewer.rewards_balance = (reviewer.rewards_balance or 0) + reward
                total_rewards += reward
                
                # Create transaction record
                trans = RewardTransaction(
                    user_id=reviewer.id,
                    amount=reward,
                    description=f"Review Earnings (Click Conversion)"
                )
                db.session.add(trans)
    
    db.session.commit()
    
    return jsonify({
        'message': 'Earnings calculated',
        'processed_clicks': total_processed,
        'conversions': total_conversions,
        'total_rewards_distributed': round(total_rewards, 2)
    })

# Admin endpoint to get earnings overview stats
@app.route('/api/admin/earnings-stats', methods=['GET'])
@admin_required
def get_earnings_stats():
    # Total earnings distributed
    total_distributed = db.session.query(db.func.sum(RewardTransaction.amount)).filter(
        RewardTransaction.amount > 0
    ).scalar() or 0.0
    
    # Pending clicks (unprocessed)
    pending_clicks = LinkClick.query.filter_by(processed=False).count()
    
    # Users with earnings
    users_earning = User.query.filter(User.rewards_balance > 0).count()
    
    # Total payouts requested (negative transactions)
    total_payouts = abs(db.session.query(db.func.sum(RewardTransaction.amount)).filter(
        RewardTransaction.amount < 0
    ).scalar() or 0.0)
    
    # Recent transactions
    recent = RewardTransaction.query.order_by(RewardTransaction.timestamp.desc()).limit(10).all()
    
    return jsonify({
        'total_distributed': round(total_distributed, 2),
        'pending_clicks': pending_clicks,
        'users_earning': users_earning,
        'total_payouts': round(total_payouts, 2),
        'recent_transactions': [t.to_dict() for t in recent]
    })

# Admin endpoint to get user earnings list
@app.route('/api/admin/user-earnings', methods=['GET'])
@admin_required
def get_user_earnings_list():
    page = request.args.get('page', 1, type=int)
    limit = request.args.get('limit', 20, type=int)
    
    # Get users with rewards, ordered by balance descending
    pagination = User.query.filter(User.rewards_balance > 0).order_by(
        User.rewards_balance.desc()
    ).paginate(page=page, per_page=limit, error_out=False)
    
    results = []
    for u in pagination.items:
        # Get transaction count for this user
        trans_count = RewardTransaction.query.filter_by(user_id=u.id).count()
        results.append({
            'id': u.id,
            'email': u.email,
            'display_name': u.display_name,
            'rewards_balance': round(u.rewards_balance or 0, 2),
            'credibility_score': u.credibility_score,
            'transaction_count': trans_count,
            'is_affiliate_associate': u.is_affiliate_associate
        })
    
    return jsonify({
        'users': results,
        'total': pagination.total,
        'pages': pagination.pages,
        'current_page': page
    })

# Admin endpoint to get specific user's earnings history
@app.route('/api/admin/user-earnings/<int:user_id>', methods=['GET'])
@admin_required
def get_user_earnings_detail(user_id):
    user = User.query.get(user_id)
    if not user:
        abort(404, description="User not found")
    
    transactions = RewardTransaction.query.filter_by(user_id=user_id).order_by(
        RewardTransaction.timestamp.desc()
    ).limit(100).all()
    
    return jsonify({
        'user': {
            'id': user.id,
            'display_name': user.display_name,
            'email': user.email,
            'rewards_balance': round(user.rewards_balance or 0, 2),
            'credibility_score': user.credibility_score
        },
        'transactions': [t.to_dict() for t in transactions]
    })

def _rewrite_media_url(url, host_url):
    """Rewrite stored media URL to use the requesting client's host.
    
    Media URLs are stored with the uploader's host (e.g. http://localhost:5000/static/uploads/...).
    This function rewrites them to use the current request's host_url so each client
    (web on localhost, emulator on 10.0.2.2, etc.) gets the correct URL.
    """
    if not url:
        return url
    # Extract the relative path after /static/
    if '/static/' in url:
        relative_path = 'static/' + url.split('/static/', 1)[1]
        return host_url.rstrip('/') + '/' + relative_path
    return url

@app.route('/api/reviews', methods=['GET'])
def get_reviews():
    page = request.args.get('page', 1, type=int)
    limit = request.args.get('limit', 10, type=int)
    
    pagination = Review.query.order_by(Review.id.desc()).paginate(page=page, per_page=limit, error_out=False)
    
    results = []
    for r in pagination.items:
        # DB relationships handle author fetch
        author = r.author
        results.append({
            'id': r.id,
            'title': r.title or 'Review',
            'text': r.text,
            'score': r.score,
            'author_name': author.display_name if author else 'Unknown',
            'author_id': r.user_id,
            'author_credibility_score': author.credibility_score if author else None,
            'rating': r.rating,
            'product_name': r.product_name or 'Product',
            'timestamp': r.timestamp,
            'helpful_count': r.helpful_count,
            'not_helpful_count': r.not_helpful_count,
            'comment_count': len(r.comments) if r.comments else 0,
            'media_urls': [_rewrite_media_url(u, request.host_url) for u in (r.media_urls or [])],
            'media_types': r.media_types or [],
            'product_link': r.product_link,
            'affiliate_tag': r.affiliate_tag,
            'link_type': r.link_type
        })
    
    return jsonify(results)

@app.route('/api/reviews', methods=['POST'])
def submit_review():
    user_id = verify_jwt()
    # Check if this is a multipart request
    if request.content_type and 'multipart/form-data' in request.content_type:
        data = request.form
    else:
        data = request.get_json() or {}

    if not data or 'text' not in data:
        abort(400, description="Missing review text")
    
    text = data['text']
    
    moderator = ReviewModerator()
    result = moderator.analyze(text)
    
    if not result['approved']:
        return jsonify({
            'status': 'rejected',
            'score': result['score'],
            'feedback': result['feedback']
        }), 400
    
    product_link = data.get('product_link')
    affiliate_tag = data.get('affiliate_tag')
    
    if product_link and not (product_link.startswith('http://') or product_link.startswith('https://')):
        abort(400, description="Invalid product link")
    
    user = User.query.get(user_id)
    is_associate = user.is_affiliate_associate if user else False
    
    final_tag = APP_AFFILIATE_TAG
    link_type = 'APP_REWARD'
    
    if is_associate and affiliate_tag and affiliate_tag.isalnum():
        final_tag = affiliate_tag
        link_type = 'USER_DIRECT'
        
    # Handle File Uploads
    media_urls = []
    media_types = []
    
    if 'files' in request.files:
        files = request.files.getlist('files')
        for file in files:
            if file.filename:
                filename = secure_filename(f"{int(time.time())}_{file.filename}")
                file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))
                full_url = f"{request.host_url}static/uploads/{filename}"
                media_urls.append(full_url)
                
                ext = filename.rsplit('.', 1)[1].lower() if '.' in filename else ''
                if ext in ['jpg', 'jpeg', 'png', 'gif', 'webp']:
                    media_types.append('image')
                elif ext in ['mp4', 'mov', 'avi']:
                    media_types.append('video')
                else:
                    media_types.append('unknown')
    
    new_review = Review(
        user_id=user_id,
        text=text,
        title=data.get('title'),
        rating=data.get('rating', 5.0),
        product_name=data.get('product_name'),
        product_link=product_link,
        affiliate_tag=final_tag,
        link_type=link_type,
        score=result['score'],
        media_urls=media_urls,
        media_types=media_types,
        timestamp=time.time()
    )
    
    db.session.add(new_review)
    db.session.commit()
    
    return jsonify({
        'status': 'approved',
        'score': result['score'],
        'review_id': new_review.id,
        'link_type': link_type,
        'message': 'Review submitted successfully',
        'media_urls': media_urls
    })

@app.route('/api/reviews/<int:review_id>', methods=['PATCH'])
def edit_review(review_id):
    user_id = verify_jwt()
    
    review = Review.query.get(review_id)
    if not review:
        abort(404, description='Review not found')
    
    if review.user_id != user_id:
        abort(403, description='You can only edit your own reviews')
        
    # Check if this is a multipart request
    if request.content_type and 'multipart/form-data' in request.content_type:
        data = request.form
    else:
        data = request.get_json() or {}
        
    if not data:
        abort(400, description='Missing update data')
        
    if 'title' in data:
        review.title = data['title']
    if 'text' in data:
        review.text = data['text']
    if 'rating' in data:
        try:
            review.rating = float(data['rating'])
        except:
            pass
    if 'product_name' in data:
        review.product_name = data['product_name']
    if 'product_link' in data:
        review.product_link = data['product_link']
    
    # Handle File Uploads (Append to existing or replace?)
    # For now, let's allow adding new files. 
    # Frontend will send 'keep_media' or similar if they want to manage deletions.
    # Simple approach: if 'files' in request.files, append them.
    if 'files' in request.files:
        files = request.files.getlist('files')
        media_urls = list(review.media_urls) if review.media_urls else []
        media_types = list(review.media_types) if review.media_types else []
        
        for file in files:
            if file.filename:
                filename = secure_filename(f"{int(time.time())}_{file.filename}")
                file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))
                full_url = f"{request.host_url}static/uploads/{filename}"
                media_urls.append(full_url)
                
                ext = filename.rsplit('.', 1)[1].lower() if '.' in filename else ''
                if ext in ['jpg', 'jpeg', 'png', 'gif', 'webp']:
                    media_types.append('image')
                elif ext in ['mp4', 'mov', 'avi']:
                    media_types.append('video')
                else:
                    media_types.append('unknown')
        
        review.media_urls = media_urls
        review.media_types = media_types

    # Support for removing media
    if 'remove_media_urls' in data:
        try:
            to_remove = json.loads(data['remove_media_urls'])
            if isinstance(to_remove, list):
                current_urls = list(review.media_urls) if review.media_urls else []
                current_types = list(review.media_types) if review.media_types else []
                
                new_urls = []
                new_types = []
                
                for i in range(len(current_urls)):
                    if current_urls[i] not in to_remove:
                        new_urls.append(current_urls[i])
                        new_types.append(current_types[i])
                
                review.media_urls = new_urls
                review.media_types = new_types
        except:
            pass

    db.session.commit()
        
    return jsonify({
        'message': 'Review updated successfully',
        'review': review.to_dict()
    })

@app.route('/api/reviews/<int:review_id>', methods=['DELETE'])
def delete_review(review_id):
    user_id = verify_jwt()
    
    review = Review.query.get(review_id)
    if not review:
        abort(404, description='Review not found')
    
    if review.user_id != user_id:
        abort(403, description='You can only delete your own reviews')
    
    # Cascade delete is handled by DB relationships usually, but we defined cascade in models
    db.session.delete(review)
    db.session.commit()
    
    return jsonify({'message': 'Review deleted successfully'})

@app.route('/api/reviews/<int:review_id>/save', methods=['POST'])
def save_review(review_id):
    user_id = verify_jwt()
    
    review = Review.query.get(review_id)
    if not review:
        abort(404, description='Review not found')
    
    saved = SavedReview.query.filter_by(user_id=user_id, review_id=review_id).first()
    
    if saved:
        db.session.delete(saved)
        db.session.commit()
        return jsonify({
            'saved': False,
            'message': 'Review unsaved successfully'
        })
    else:
        new_save = SavedReview(user_id=user_id, review_id=review_id)
        db.session.add(new_save)
        db.session.commit()
        return jsonify({
            'saved': True,
            'message': 'Review saved successfully'
        })

def update_author_credibility(review, vote_type, action):
    """
    Update review author's credibility score based on vote.
    Score ranges from 0 to 100.
    
    Args:
        review: The Review object
        vote_type: 'HELPFUL' or 'NOT_HELPFUL'
        action: 'add' (new vote) or 'remove' (vote removed/reversed)
    """
    author = review.author
    if not author:
        return
    
    # Ensure score is initialized (for migrated users)
    if author.credibility_score is None:
        author.credibility_score = 50
    
    if action == 'add':
        # Adding a new vote
        if vote_type == 'HELPFUL':
            author.credibility_score = min(100, author.credibility_score + 1)
        else:  # NOT_HELPFUL
            author.credibility_score = max(0, author.credibility_score - 1)
    elif action == 'remove':
        # Removing a vote (reversing its effect)
        if vote_type == 'HELPFUL':
            author.credibility_score = max(0, author.credibility_score - 1)
        else:  # NOT_HELPFUL
            author.credibility_score = min(100, author.credibility_score + 1)


@app.route('/api/reviews/<int:review_id>/vote', methods=['POST'])
def vote_review(review_id):
    """Submit or update a vote (HELPFUL or NOT_HELPFUL) for a review"""
    user_id = verify_jwt()
    
    review = Review.query.get(review_id)
    if not review:
        abort(404, description='Review not found')
    
    data = request.get_json()
    if not data or 'vote_type' not in data:
        abort(400, description='vote_type is required (HELPFUL or NOT_HELPFUL)')
    
    vote_type = data['vote_type'].upper()
    if vote_type not in ['HELPFUL', 'NOT_HELPFUL']:
        abort(400, description='vote_type must be HELPFUL or NOT_HELPFUL')
    
    # Check for existing vote
    existing_vote = ReviewVote.query.filter_by(user_id=user_id, review_id=review_id).first()
    
    if existing_vote:
        if existing_vote.vote_type == vote_type:
            # Same vote - remove it (toggle off)
            if vote_type == 'HELPFUL':
                review.helpful_count = max(0, review.helpful_count - 1)
            else:
                review.not_helpful_count = max(0, review.not_helpful_count - 1)
            # Update author credibility (reverse the vote effect)
            update_author_credibility(review, vote_type, 'remove')
            
            db.session.delete(existing_vote)
            db.session.commit()
            return jsonify({
                'success': True,
                'action': 'removed',
                'vote_type': None,
                'helpful_count': review.helpful_count,
                'not_helpful_count': review.not_helpful_count
            })
        else:
            # Different vote - update it
            if existing_vote.vote_type == 'HELPFUL':
                review.helpful_count = max(0, review.helpful_count - 1)
            else:
                review.not_helpful_count = max(0, review.not_helpful_count - 1)
            
            existing_vote.vote_type = vote_type
            
            if vote_type == 'HELPFUL':
                review.helpful_count += 1
            else:
                review.not_helpful_count += 1
            
            # Update author credibility (remove old effect, add new effect)
            update_author_credibility(review, existing_vote.vote_type, 'remove')
            update_author_credibility(review, vote_type, 'add')
            
            db.session.commit()
            return jsonify({
                'success': True,
                'action': 'changed',
                'vote_type': vote_type,
                'helpful_count': review.helpful_count,
                'not_helpful_count': review.not_helpful_count
            })
    else:
        # New vote
        new_vote = ReviewVote(user_id=user_id, review_id=review_id, vote_type=vote_type)
        db.session.add(new_vote)
        
        if vote_type == 'HELPFUL':
            review.helpful_count += 1
        else:
            review.not_helpful_count += 1
        
        # Update author credibility (add vote effect)
        update_author_credibility(review, vote_type, 'add')
        
        db.session.commit()
        return jsonify({
            'success': True,
            'action': 'added',
            'vote_type': vote_type,
            'helpful_count': review.helpful_count,
            'not_helpful_count': review.not_helpful_count
        })

@app.route('/api/reviews/saved', methods=['GET'])
def get_saved_reviews():
    user_id = verify_jwt()
    
    saved_entries = SavedReview.query.filter_by(user_id=user_id).order_by(SavedReview.saved_at.desc()).all()
    
    results = []
    for entry in saved_entries:
        review = Review.query.get(entry.review_id)
        if review:
            # We construct a dict similar to to_dict but with saved_at
            r_dict = review.to_dict()
            r_dict['saved_at'] = entry.saved_at
            results.append(r_dict)
            
    return jsonify(results)

def convert_to_affiliate_link(original_url, affiliate_tag):
    """
    Convert a product URL to an affiliate link for academic demo purposes.
    Supports: Amazon, Flipkart, Meesho, Myntra
    
    Rules:
    - Preserve the ENTIRE original URL path
    - Only append affiliate tracking parameters
    - Return unsupported URLs unchanged
    
    This is for DEMO purposes only - not real affiliate processing.
    """
    from urllib.parse import urlparse, parse_qs, urlencode, urlunparse
    
    try:
        parsed = urlparse(original_url)
        domain = parsed.netloc.lower()
        
        # Amazon: Append tag parameter
        if 'amazon' in domain:
            # Parse existing query parameters
            params = parse_qs(parsed.query)
            # Add/override the tag parameter
            params['tag'] = [affiliate_tag]
            # Rebuild query string
            new_query = urlencode(params, doseq=True)
            # Reconstruct URL with new query
            return urlunparse((
                parsed.scheme,
                parsed.netloc,
                parsed.path,
                parsed.params,
                new_query,
                parsed.fragment
            ))
        
        # Flipkart: Append affid parameter  
        elif 'flipkart' in domain:
            params = parse_qs(parsed.query)
            params['affid'] = [affiliate_tag]
            new_query = urlencode(params, doseq=True)
            return urlunparse((
                parsed.scheme,
                parsed.netloc,
                parsed.path,
                parsed.params,
                new_query,
                parsed.fragment
            ))
        
        # Meesho: Append affid parameter
        elif 'meesho' in domain:
            params = parse_qs(parsed.query)
            params['affid'] = [affiliate_tag]
            new_query = urlencode(params, doseq=True)
            return urlunparse((
                parsed.scheme,
                parsed.netloc,
                parsed.path,
                parsed.params,
                new_query,
                parsed.fragment
            ))
        
        # Myntra: Append affid parameter
        elif 'myntra' in domain:
            params = parse_qs(parsed.query)
            params['affid'] = [affiliate_tag]
            new_query = urlencode(params, doseq=True)
            return urlunparse((
                parsed.scheme,
                parsed.netloc,
                parsed.path,
                parsed.params,
                new_query,
                parsed.fragment
            ))
        
        # Unsupported platform: return original URL unchanged
        else:
            return original_url
            
    except Exception as e:
        # If any error occurs, return original URL to be safe
        print(f"[AFFILIATE] URL conversion error: {e}")
        return original_url

@app.route('/api/reviews/redirect/<int:review_id>', methods=['GET'])
def redirect_to_product(review_id):
    review = Review.query.get(review_id)
    if not review or not review.product_link:
        abort(404)
    
    click = LinkClick(
        review_id=review_id,
        ip=request.remote_addr,
        link_type=review.link_type
    )
    db.session.add(click)
    db.session.commit()
    
    product_link = review.product_link
    tag = review.affiliate_tag or APP_AFFILIATE_TAG
    # Use proper URL conversion that preserves URL structure
    final_url = convert_to_affiliate_link(product_link, tag)
    
    return redirect(final_url, code=302)

@app.route('/api/reviews/<int:review_id>/comments', methods=['GET'])
def get_comments(review_id):
    if not Review.query.get(review_id):
        abort(404, description='Review not found')
    
    comments = Comment.query.filter_by(review_id=review_id).order_by(Comment.timestamp.asc()).all()
    return jsonify([c.to_dict() for c in comments])

@app.route('/api/reviews/<int:review_id>/comment', methods=['POST'])
def post_comment(review_id):
    user_id = verify_jwt()
    
    review = Review.query.get(review_id)
    if not review:
        abort(404, description='Review not found')
        
    data = request.get_json()
    if not data or 'text' not in data:
        abort(400, description='Missing comment text')
        
    text = data['text'].strip()
    if not text:
        abort(400, description='Comment cannot be empty')
        
    comment = Comment(
        review_id=review_id,
        user_id=user_id,
        text=text
    )
    db.session.add(comment)
    
    # Update count
    review.comment_count += 1
    
    # Notification
    if review.user_id != user_id:
        commenter = User.query.get(user_id)
        notif = Notification(
            user_id=review.user_id,
            type='COMMENT',
            message=f'{commenter.display_name} commented on your review: "{review.title}"',
            related_id=review_id
        )
        db.session.add(notif)
        
    db.session.commit()
    
    return jsonify(comment.to_dict()), 201

@app.route('/api/comments/<int:comment_id>', methods=['PATCH'])
def edit_comment(comment_id):
    user_id = verify_jwt()
    
    comment = Comment.query.get(comment_id)
    if not comment:
        abort(404, description='Comment not found')
        
    if comment.user_id != user_id:
        abort(403, description='You can only edit your own comments')
    
    # Logic for edit... (Assuming simplified for minimal check compliance)
    # The original file didn't fully implement the edit logic body in the snippet shown, 
    # but likely it had text update.
    data = request.get_json()
    if data and 'text' in data:
        comment.text = data['text']
        db.session.commit()

    return jsonify(comment.to_dict())

@app.route('/api/comments/<int:comment_id>', methods=['DELETE'])
def delete_comment(comment_id):
    user_id = verify_jwt()
    
    comment = Comment.query.get(comment_id)
    if not comment:
        abort(404, description='Comment not found')
        
    if comment.user_id != user_id:
        user = User.query.get(user_id)
        # Allow admin to delete
        if not user or not user.is_admin:
            abort(403, description='You can only delete your own comments')
            
    # Update review comment count
    review = Review.query.get(comment.review_id)
    if review:
        review.comment_count = max(0, review.comment_count - 1)
        
    db.session.delete(comment)
    db.session.commit()
    
    return jsonify({'message': 'Comment deleted successfully'})

@app.route('/static/uploads/<path:filename>')
def serve_upload(filename):
    return send_from_directory(app.config['UPLOAD_FOLDER'], filename)

if __name__ == '__main__':
    app.run(host='0.0.0.0', debug=True, port=5000)
