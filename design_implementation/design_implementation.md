# Chapter 5: Design Implementation

This chapter is about the realisation of the concepts and ideas developed earlier. It describes the tools and scripts used, the module hierarchy of the system, critical pieces of code, and the problems encountered during implementation and how they were overcome.

Do not attempt to describe all the code in the system, and do not include large pieces of code in this section. Instead pick out and describe just the pieces of code which, for example:

*   are especially critical to the operation of the system;
*   you feel might be of particular interest to the reader for some reason;
*   illustrate a non-standard or innovative way of implementing an algorithm, data structure, etc.

You should also mention any unforeseen problems you encountered when implementing the system and how and to what extent you overcome them.

Complete source code should be provided separately as an appendix.

This chapter includes the following subsections.

1.  Brief description about the Tools/Scripts for Implementation
2.  Module Hierarchy
3.  Coding
4.  Problems Encountered

## 1. Brief description about the Tools/Scripts for Implementation

The implementation of the EyeTrust platform utilizes a robust stack of modern technologies for both the frontend mobile application and the backend API.

### Frontend Technologies
*   **Flutter (SDK >=3.0.0 <4.0.0):** Chosen for its ability to compile to native code for both Android and iOS from a single codebase, ensuring high performance and a consistent UI.
*   **Dart:** The programming language used for Flutter development.
*   **Provider (^6.1.1):** Utilized for state management to efficiently handle data flow across the application.
*   **http (^1.6.0):** For making asynchronous HTTP requests to the backend API.
*   **url_launcher (^6.2.3):** Critical for handling deep links and opening external affiliate product pages.
*   **shared_preferences (^2.2.2):** Used for persistent local storage of simple data like login tokens and user settings.

### Backend Technologies
*   **Python (3.x):** The core language for the backend server.
*   **Flask:** A lightweight WSGI web application framework used to build the RESTful API.
*   **Flask-SQLAlchemy & Flask-Migrate:**  ORM and migration tools for managing the database schema effectively.
*   **PyJWT:** For generating and verifying JSON Web Tokens (JWT) to secure API endpoints.
*   **Bcrypt:** For secure password hashing.
*   **TextBlob:** A natural language processing library used for the sentiment analysis component of the review moderation system.
*   **Rembg:** A background removal tool used to process uploaded product images for a cleaner UI.

## 2. Module Hierarchy

The project is structured into two main components: the Flutter frontend (`lib/`) and the Flask backend (`backend/`).

### Mobile Application (Frontend)
The frontend follows a feature-first architecture layered by function:

```
lib/
├── models/             # Data models (User, Review, Product)
├── screens/            # UI Views
│   ├── auth/           # Login, Register, Forgot Password screens
│   ├── home/           # Main feed and navigation
│   ├── onboarding/     # Introduction slides for new users
│   ├── profile/        # User profile and settings
│   └── reviews/        # Review creation and detail views
├── services/           # Business Logic & API Communication
│   └── api_service.dart # Centralized HTTP handler
├── widgets/            # Reusable UI Components
│   ├── common/         # Buttons, Input fields, Loaders
│   └── reviews/        # ReviewDisplayCard, CommentWidget
├── utils/              # Helper functions (Validators, Formatters)
└── main.dart           # Application Entry Point
```

### API Server (Backend)
The backend is structured to separate concerns between routing, data modeling, and core logic:

```
backend/
├── app.py              # Application factory, configuration, and API routes
├── db_models.py        # SQLAlchemy database models (User, Review, OtpCode)
├── extensions.py       # Flask extension initialization (DB, Migrate)
├── moderator.py        # Logic for content moderation and analysis
├── sms_utils.py        # Utilities for OTP generation and SMS dispatch
├── static/             # Static files and user uploads
└── uploads/            # Directory for storing processed user images
```

## 3. Coding

This section highlights critical and innovative code segments that drive the core functionality of EyeTrust.

### AI-Powered Content Moderation
A sophisticated `ReviewModerator` class ensures that all user-submitted reviews meet quality standards before being published. This automated system reduces the need for manual moderation.

```python
# backend/moderator.py

class ReviewModerator:
    def analyze(self, text: str) -> dict:
        """
        Analyzes review text to return a quality score (0.0 - 1.0)
        and specific feedback.
        """
        score = 1.0
        feedback = []
        
        # 1. Sentiment & Subjectivity Check
        blob = TextBlob(text)
        # penalize highly opinionated but short reviews
        if abs(blob.sentiment.polarity) > 0.8 and len(text.split()) < 15:
             score -= 0.2
             feedback.append("Review seems extremely biased but lacks detail.")

        # 2. Spam Detection (Repeated Characters)
        if re.search(r'(.)\1{3,}', text):
            score -= 0.5
            feedback.append("Review contains repeated characters.")
            
        return {'score': max(0.0, score), 'approved': score >= 0.3}
```

### Dual-Channel Authentication Flow
A unique feature of the system is its ability to handle both Email and Phone Number registrations through a single unified interface. The backend automatically detects the input type and routes the user to the correct verification flow (Link for Email, OTP for Phone).

```python
# backend/app.py (Conceptual Snippet)

@app.route('/api/auth/register', methods=['POST'])
def register_user():
    data = request.get_json()
    identifier = data.get('identifier')
    
    # Auto-detect identifier type
    if '@' in identifier:
        # Email Flow: Send verification link
        send_verification_email(identifier)
    else:
        # Phone Flow: Generate and send OTP
        otp_code = generate_otp()
        send_otp_sms(identifier, otp_code)
        
    return jsonify({'method': 'email' if '@' in identifier else 'phone'})
```

## 4. Problems Encountered

During the implementation phase, several challenges were encountered.

### 4.1. Deep Linking and Redirects
*   **Problem:** Affiliate links are often shortened (e.g., bit.ly), which caused "Page Not Found" errors when users tried to open them in the app's integrated web view, as the initial redirect was not handled correctly.
*   **Solution:** We implemented a URL sanitizer on the client side that resolves the final destination URL before attempting to launch content. Additionally, we enforced `LaunchMode.externalApplication` to open these links in the user's default browser, which handles redirects more robustly than the in-app web view.

### 4.2. Android Emulator Connectivity
*   **Problem:** The Flutter application running on the Android Emulator could not connect to the Flask backend running on `localhost:5000`. The emulator treats `localhost` as its own loopback interface, not the host machine's.
*   **Solution:** The API service was updated to check the platform at runtime. For Android emulators, the specific IP address `10.0.2.2` is used to bridge the connection to the host's localhost, while `127.0.0.1` is used for iOS and Web during development.

### 4.3. Inconsistent User-Uploaded Content
*   **Problem:** When users posted reviews, the product images they uploaded often had cluttered backgrounds, making the feed look unprofessional and inconsistent.
*   **Solution:** We integrated the `rembg` Python library into the image upload pipeline. This allows the system to (optionally) remove the background from uploaded images, standardizing the visual presentation of products across the platform.

### 4.4. Credibility Score Logic
*   **Problem:** Initially, the user credibility score was too volatile, fluctuating wildly with every single vote.
*   **Solution:** We implemented a weighted algorithm in the `User` model where the score (0-100) is updated incrementally. Positive interactions increase the score by a small fraction, while negative interactions decrease it more significantly to deter bad actors, stabilizing the metric over time.
