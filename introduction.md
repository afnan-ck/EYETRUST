# Chapter 1
# INTRODUCTION

This project, **EyeTrust**, is an innovative affiliate marketing and product review ecosystem designed to bridge the gap between consumers and affiliate programs through a transparent, high-integrity platform. Unlike traditional review sites, EyeTrust focuses on "Smart Links" and user credibility to ensure that reviews are genuine and rewarding for both the reviewer and the reader.

The following sections provide a detailed overview of the system architecture, its technological foundation, and its core contributions to the field of affiliate marketing.

### 1. About the proposed work, underlying technologies and techniques
The proposed work involves the development of a comprehensive cross-platform mobile application and a supporting backend infrastructure. The system is designed to automate the process of converting regular product links into affiliate-enabled links while maintaining a high standard of content quality through automated moderation.

**Underlying Technologies:**
*   **Frontend (Mobile App):** Built using the **Flutter SDK**, a modern framework by Google for crafting high-performance, natively compiled applications for Android and iOS. The **Dart** programming language powers the app's logic, utilizing the **Provider** pattern for efficient state management.
*   **Backend (REST API):** Developed using the **Flask** framework in **Python**. It handles complex business logic, including user authentication, data persistence via **SQLAlchemy (SQLite)**, and content processing.
*   **Natural Language Processing (NLP):** Integrated with the **TextBlob** library to perform sentiment analysis and quality scoring on user reviews, ensuring content integrity.
*   **Computer Vision (CV):** Leverages the **Rembg** library to automatically remove backgrounds from user-uploaded product photos, ensuring a clean and professional UI.

### 2. Project Profile
*   **Title:** EyeTrust: An Intelligent Ecosystem for Affiliate Marketing and Verified Reviews.
*   **Area:** Cross-platform Mobile Application Development & Scalable Web API Services.
*   **Category:** E-commerce / Fintech / Social Productivity.
*   **Target Audience:** Consumers seeking reliable product feedback and content creators interested in seamless affiliate monetization.

### 3. About the Organization
The project work is carried out as a fulfillment of the academic requirements for the **Bachelor of Computer Application (BCA)** program. The development environment and project lifecycle have been managed independently to demonstrate proficiency in full-stack development and system architecture.
*[Note: You may update this section with your specific College/University name if required]*

### 4. Major Contributions of the Project Work
The EyeTrust platform introduces several significant technological contributions:
*   **Automated Review Moderation:** Implementation of an AI-driven moderation engine that evaluates the quality, sentiment, and legitimacy of reviews in real-time.
*   **Dynamic Credibility Scoring:** A sophisticated reputation system that assigns scores to users based on community feedback (upvotes/downvotes), deterring spam and rewarding high-quality contributors.
*   **Intelligent Asset Processing:** Integration of server-side background removal tools to standardize product presentation without requiring user effort.
*   **Secure Dual-Auth Flow:** A unified authentication system supporting both OTP-based phone verification and email-based link verification, ensuring high security and user accessibility.
