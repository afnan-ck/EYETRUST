# Chapter 5

# SYSTEM TESTING

## 5.1 TYPES OF TESTING

Testing is very important in determining the reliability and efficiency of software, and hence it is very crucial stage in software development. Tests are conducted on the software to evaluate its performance at different levels.

Software testing determines the correctness, completeness, and quality of software being developed. Validation refers to the process of checking that the developed software meets the requirements specified by the user. The activities involved in the testing phase basically evaluate the capability of that system meets its requirements. The main objective of software testing is to detect errors in the software. Errors occur if some part of developed system is found to be incorrect, incomplete. Test techniques include, but are not limited to, the process of executing a program or application with the intent of finding software bugs (errors or other defects).

There are two major type of testing they are:

1) White box testing

2) Black box testing

### 5.1.1 White-Box Testing

Testing are performed to ensure that all internal operation of the software is performed according to the specification of the user. This is called white box testing. White box testing (also known as clear box testing, glass box testing, and structural testing) is a method of testing software that tests internal structures or workings of an application, as opposed to its functionality. White-box testing can be applied at the unit, integration and system testing more frequently today.

Tests are based on coverage of code statements, branches, paths, and conditions. Also, the tests are based on knowledge of the logic of an application code.

In the **EyeTrust** project, white-box testing was primarily conducted on the backend API logic using the `unittest` framework.

#### Unit Testing
Individual components of the system were tested in isolation to ensure they function correctly. Key areas included:

*   **Content Moderation Logic:** The `ReviewModerator` class in `backend/moderator.py` was tested to verify that it correctly calculates credibility scores based on text length, sentiment, and repetition.
    *   *Test Case:* Inputting a review with repeated characters (e.g., "Gooooood") to ensure the spam detection penalty is applied.
    *   *Test Case:* Inputting a short, biased review to verify the subjectivity penalty.

*   **Authentication & OTP:** The functions in `backend/sms_utils.py` and endpoints in `backend/app.py` were tested to ensure:
    *   OTP codes are generated with the correct length (6 digits).
    *   Expiration logic (e.g., codes expire after 30 minutes) works as expected.
    *   Rate limiting prevents abuse of the SMS service.

*   **Database Models:** The `db_models.py` schema was validated to ensure relationships between `User`, `Review`, and `Comment` entities are correctly enforced and that cascading deletes work (e.g., deleting a user removes their reviews).

### 5.1.2 Black-Box Testing

Black Box Testing is testing the software without any knowledge of the internal implementation. The tester interacts with the system's user interface and inputs to verify that the outputs meet the specified requirements.

In **EyeTrust**, black-box testing focused on the Flutter mobile application flow and user experience.

#### Functional Testing
*   **User Registration & Login:**
    *   *Test:* Registering with a valid email and clicking the verification link.
    *   *Test:* Registering with a phone number and entering the received OTP.
    *   *Test:* Attempting to login with an invalid password or non-existent user.
    *   *Expected Result:* Successful access for valid credentials; error messages for invalid ones.

*   **Review Submission:**
    *   *Test:* A user submits a review with text, rating, and a product link.
    *   *Verification:* The review appears in the main feed and the user's profile immediately.
    *   *Validation:* The "Read More" button appears for long text, and the product link opens correctly in an external browser.

*   **Affiliate Link Tracking:**
    *   *Test:* Clicking a "Shop" button on a review.
    *   *Verification:* The system logs a `LinkClick` entry in the database.
    *   *Verification:* The user is redirected to the correct product page (e.g., Amazon/Flipkart) without a 404 error.

#### Compatibility Testing
*   **Device Compatibility:** The app was tested on various Android emulators (Pixel 4, Pixel 6) and physical devices to ensure the UI adapts to different screen sizes.
*   **Theme Testing:** Verified that all text and components remain visible and readable in both Light and Dark modes.

## 5.2 TESTING STRATEGY

### 5.2.1 Unit Testing

The process on each individual module is ensured that it functions properly as a unit. Sample data is given for unit testing. During unit testing the functionality of the program unit, validation and limiting are testing. This testing carried out during programming stage itself. In this testing each module is found to be working satisfactorily as regards to the expected output from the module.

**In EyeTrust:**
*   **Backend Modules:** Individual Python classes like `ReviewModerator` were tested in isolation. For example, the `analyze` method was fed specific strings to verify it returned the correct `{'score': ..., 'approved': ...}` dictionary structure without needing a running database.
*   **Frontend Widgets:** Flutter widgets were tested to ensure they render correctly with given parameters.

### 5.2.2 Integration Testing

In this integration testing the modules are check one by one up to end module. Data can be grossed across an interface; one module can have adverse efforts on another. Integration testing is systematic testing for construction the program structure while at the same time conducting tests to uncover errors associated with in the interface. Thus, in the integration testing stop, all the uncovered are corrected for the text testing steps.

**In EyeTrust:**
*   **API-Frontend Integration:** We tested the complete flow where the Flutter frontend communicates with the Flask backend.
    *   *Scenario:* A user clicking "Register" in the mobile app triggers an HTTP POST request to the `/api/auth/register` endpoint. We verified that the data sent by the app (phone number) was correctly received by the backend, processed into a database entry, and that the success response was correctly parsed by the app to navigate to the OTP screen.
*   **Database Integration:** Verified that the `app.py` routes correctly interact with the MySQL/SQLite database to persist data like Reviews and Comments across server restarts.

### 5.2.3 Output Testing

In output testing each test has a different purpose all the work should verify that all the system elements have been properly integration and perform allocated functions. No system could be useful if it does not produce the required output. Here, output testing is done by checking whether the data being updated through database coming in the correct portion and position of the website template.

**In EyeTrust:**
*   **Review Display:** We verified that when a user posts a review (Input), the data stored in the database is correctly retrieved and displayed in the Home Screen feed (Output). This included checking that the user's name, profile photo, and review text appeared in the correct UI elements of the `ReviewCard` widget.
*   **Credibility Score:** We scrutinized the Profile Screen to ensure the calculated `credibility_score` (an integer output) matched the expected value based on the user's history of upvotes and approved reviews.

### 5.2.4 Validation Testing

At the conclusion of integration testing software is completely assembled as a package, interfacing errors have been uncovered and corrected and a final series of software tests begins, validation test begins. Validation test can be defined in many ways, but the simple definition is that validation succeeds when the software function in a manner that can reasonably expected by the examiners. Proposed system under consideration has been tested by using validation testing and found to be working satisfactorily.

**In EyeTrust:**
*   **Requirement Verification:** We validated against the user's core requirement: "Reviews must be trustworthy." We performed checks where users posted known spam reviews. The system satisfactorily flagged these reviews with a low credibility score (<50) and hid them from the main feed, proving the system meets its trust validation goals.
*   **Affiliate Workflow:** We validated the requirement that users should be able to monetize their content. We verified that when an external user purchases a product through a generated link, the `LinkClick` count increments, validating the core business logic.

### 5.2.5 Module Testing

This is also known as unit testing. Unit testing focuses on the verification of the smallest unit of software design of the module. In this each module was found to be working satisfactory as per the expected output of the module.

**In EyeTrust:**
*   Since Module Testing is synonymous with Unit Testing, we reinforced our testing of specific isolated components such as the `LinkClick` processing module. We verified that a single click event correctly parses the IP address and determines if the click is valid (not a bot), ensuring this specific module works satisfactorily before integrating it with the larger reward system.

### 5.2.6 User Acceptance Testing

User acceptance of system is the key factor of the success of any system. The system under study is tested for the user acceptance by constantly keeping in touch with the prospective system users at the time of developing and making changes wherever required.

**In EyeTrust:**
*   **Beta Testing:** We released a beta version of the app to a small group of users. Their feedback led to specific UI changes, such as increasing the size of the "Shop" button to make it more tappable.
*   **Process Verification:** Users confirmed that the "Read More / Read Less" text expansion feature was intuitive and improved the scrolling experience, validating that the system implementation aligns with user expectations for a modern social content app.

## 5.3 SYSTEM SECURITY

Security is a paramount concern for the **EyeTrust** platform, given its focus on user-generated reviews and affiliate links. Several layers of security have been implemented and tested:

*   **Authentication & Authorization:** The system uses JSON Web Tokens (JWT) for secure authentication. Upon successful login or registration, the Flask backend issues a token that must be included in the headers of subsequent API requests. This ensures that only authenticated users can post reviews or comments.
*   **Password Security:** User passwords are never stored in plain text. We utilize the `werkzeug.security` library to hash passwords before they are saved to the database. This protects user credentials even in the event of a database breach.
*   **Input Validation & Sanitization:** All incoming data from the mobile app is validated on the backend. For example, the registration endpoint checks for valid email formats and required fields. Additionally, product links are sanitized to prevent common vulnerabilities and ensure they correctly redirect to e-commerce platforms.
*   **OTP Security:** One-Time Passwords used for phone verification have a limited lifespan (30 minutes) and are backed by rate-limiting logic to prevent brute-force attacks on the SMS verification system.

## 5.4 CONCLUSION AND FUTURE SCOPE

### 5.4.1 Conclusion
The development of the **EyeTrust** affiliate app has successfully addressed the core challenge of building a trustworthy review ecosystem. By integrating a dynamic credibility scoring system and an automated affiliate link conversion engine, the platform provides value to both content creators and product seekers. The testing phase confirms that the system is robust, secure, and user-friendly across both mobile and backend components.

### 5.4.2 Future Scope
While the current version of **EyeTrust** meets its primary objectives, several areas for future enhancement have been identified:
*   **AI-Enhanced Moderation:** Integrating advanced NLP models to detect subtle biases or sophisticated AI-generated fake reviews.
*   **Expansion of E-commerce Support:** Adding deep-linking support for a wider range of international e-commerce platforms beyond the initial set.
*   **Advanced Analytics:** Providing users with detailed dashboards to track their link performance and credibility trends over time.
*   **In-App Rewards Wallet:** A more integrated system for users to managed and redeem their affiliate earnings directly within the app.

## 5.5 REGRESSION TESTING

Regression testing was performed whenever new features were added or bugs were fixed to ensure that existing functionality remained intact.

*   **Image Loading Fix (Android Emulator):** A critical issue where product images were not displaying in the Android emulator was identified. The fix involved adjusting the `ApiConfig` to dynamically replace `localhost` with the emulator-specific IP (`10.0.2.2`) for image URLs. Regression tests verified that this fix allowed images to load correctly without breaking image displays on physical devices or other platforms like Web and iOS.
