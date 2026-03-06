# Environmental Details

This section details the specific hardware and software configurations used for the development and deployment of the **EyeTrust** project.

## 1. Software Requirements

The project follows a full-stack architecture with a decoupled frontend and backend, integrated via RESTful APIs.

### 1.1 Backend Configuration (Server-Side)
The backend is responsible for data management, AI-driven moderation, and secure authentication.

*   **Runtime Environment:** Python 3.9.x
*   **Web Framework:** Flask 3.0.x (with Flask-CORS for cross-origin resource sharing)
*   **Database Engine:** MySQL 8.0 (Relational Database Management System)
*   **ORM Layer:** Flask-SQLAlchemy with `pymysql` driver
*   **Authentication:** `PyJWT` for token-based security and `bcrypt` for password hashing
*   **Intelligence Layer (NLP):** `TextBlob` for sentiment analysis and automated review scoring
*   **Asset Processing:** `Rembg` for automated background removal from product photography
*   **Data Science Tools:** `NumPy`, `Scikit-learn` for credibility modeling
*   **Infrastructure Support:** `python-dotenv` for configuration management and `cryptography` for secure data handling

### 1.2 Frontend Configuration (Client-Side)
The user interface is developed as a cross-platform mobile application targeting high-performance environments.

*   **SDK:** Flutter SDK (version 3.0.0 or higher)
*   **Language:** Dart 3.x
*   **State Management:** Provider pattern for reactive data binding
*   **Network Interaction:** `http` package for REST API communication
*   **Identity & Input:** `intl_phone_number_input` for global user onboarding
*   **User Interface:** `google_fonts`, `shimmer` (loading states), and `fl_chart` (data visualization)
*   **Media Handling:** `cached_network_image`, `image_picker`, and `video_player`

### 1.3 Development Tools
*   **IDE:** Visual Studio Code (with Flutter and Python extensions)
*   **API Testing:** Postman / Insomnia
*   **Version Control:** Git & GitHub
*   **Android Emulator:** Pixel 6 (API Level 31) / physical testing device

---

## 2. Hardware Requirements

### 2.1 Development/Build Machine
*   **Processor:** Quad-core Intel Core i5 or AMD Ryzen 5 (Minimum)
*   **Memory (RAM):** 8 GB Minimum (16 GB Recommended for Emulator performance)
*   **Disk Space:** 50 GB of free space (SSD preferred)
*   **Graphics:** Integrated or Dedicated graphics capable of OpenGL 2.0+

### 2.2 Deployment Environment (Server)
*   **CPU:** 2 vCPUs (Scalable)
*   **RAM:** 4 GB Minimum
*   **Network:** Dedicated static IP with SSL/TLS encryption support

### 2.3 Target End-User Devices
*   **Android Devices:** Android 5.0 (Lollipop) or Above
*   **iOS Devices:** iOS 11.0 or Above
