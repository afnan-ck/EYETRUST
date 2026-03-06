# Chapter 7

# SYSTEM MAINTENANCE

## 7.1 Maintenance

The maintenance phase of the software cycle is the time in which a software product forms useful work. After a system is successfully implemented, it should be maintained in a proper manner. System maintenance is an important aspect in the software development life cycle. The need for maintenance is to make it adaptable to the changes in the environment. There may be social, technical, and other environmental changes, which reflects a system to be implemented. Software produce enhancement that may provide new functional capabilities, improving administrator displays and mode of interaction, upgrading the performance characteristics of the system. So only through proper system maintenance procedures, the system can be adapted to cop up with these changes. Software maintenance is of course far more than "Finding mistakes". We may define maintenance by describing four activities. Those are undertaken after a program is released for use. The first maintenance activity occurs because it is unreasonable to assume that software testing will uncover all latent errors in a large software system. During the use of any large program, errors will occur and be reported to the developer. The process that include that the diagnosis and correction of one or more errors is called corrective maintenance. The second activity that contributes to a definition of maintenance occurs because of the rapid change that is encountered in every aspects of computing. Therefore, adaptive maintenance is an activity that modifies software interface with a changing environment is so common. After a system is successfully implemented, it should be maintained in a proper manner. System maintenance is performing to make the system adaptable to the changing environment.

### 7.1.1 Corrective Maintenance

In software testing user will not uncover the errors in the system. During the use of any large program errors will occur and reported to the developer.

**In EyeTrust:**
*   **Deep Link Fixes:** Addressing issues where external product links were not opening correctly in certain browser environments.
*   **Emulator Connectivity:** Fixing the `localhost` connection refusal error on Android emulators by updating the API base URL configuration to `10.0.2.2`.
*   **Crash Resolution:** Monitoring error logs (via Sentry or similar logging) to fix unhandled exceptions during the review submission process.

### 7.1.2 Adaptive Maintenance

It is an activity that modifies the entire system to properly interact with the changing environment.

**In EyeTrust:**
*   **OS Updates:** Updating the Flutter SDK and dependencies to ensure the app remains compatible with the latest versions of Android (e.g., Android 14) and iOS.
*   **API Changes:** Modifying the backend to handle changes in third-party services, such as updates to SMS gateway providers or email delivery APIs.
*   **Library Upgrades:** Regularly updating `pubspec.yaml` packages like `webview_flutter` or `http` to their latest secure versions.

### 7.1.3 Perfective Maintenance

It is performed to enhance the system by making modifications in the program to meet the users changing needs.

**In EyeTrust:**
*   **UI/UX Enhancements:** Adding the "Read More / Read Less" feature to review cards to improve readability for long posts, based on user feedback.
*   **Performance Optimization:** optimizing the image loading process by implementing caching with `cached_network_image` to reduce data usage and improve scrolling smoothness.
*   **New Features:** Introducing "Dark Mode" support to align with modern user preferences and reduce eye strain.

## 7.2 System Security

Security involves both policies and mechanisms to protect the data and ensures that it is not accessed, altered or deleted without proper authorization. There are two dimensions for the protection of data in the data base. The logged user can only perform the operations. This ensures that the confidentiality of the data is maintained, second, the data must be protected from accidental or intentional corruption or destruction. The security features are considered while developing the system, so as to avoid the errors and omissions that may lead to serious problems. The system may have to face the unwanted events called threats. A threat to a computer system is any events that adversely affect the one or more assets or resources, which make up the system.

**An event can be any of the following:**
*   Interruption of communication.
*   Destruction of hardware.
*   Modification of software/Removal of programs.
*   Disclosure of information.

**There are many methods for handling a threat:**
*   Avoid it by altering the design.
*   Threat retention.
*   Threat reduction that is the frequency of occurrence of a treat is reduced.

The security measures of a computer system should be specified at an early stage in the design of the system. During the system operation each user should understand the procedures required to keep the system secure. There are many possible threats to the security and integrity of any system where more than one user is associated with the system. Software integrity has become increasingly important. The attribute measures a system's ability to withstand attacks, both accidental and intentional on its security. Attacks can be made on all the three components of software: programs, data and documents.

In this project the data security, data validation checking methods are applied using a password authentication. All the data, which is entered by the administrator, will be valid.

**Security Measures in EyeTrust:**
*   **Passsword Hashing:** We utilize **Bcrypt** to hash user passwords before storing them in the database. This ensures that even if the database is compromised, the actual passwords remain protected and unreadable.
*   **Access Control (JWT):** Every API request that accesses sensitive data requires a valid **JSON Web Token (JWT)** in the header (`Authorization: Bearer <token>`). This ensures that only authenticated users can view or modify their profiles and post reviews.
*   **Input Validation:** To prevent SQL injection and Cross-Site Scripting (XSS), the `ReviewModerator` class validates all user-submitted text. We specifically screen URLs to ensure they are valid http/https links and do not contain malicious payloads.
*   **Secure Communication:** All communication between the Flutter app and the Flask backend is designed to run over **HTTPS**, ensuring "Interruption of communication" does not lead to data leakage.
