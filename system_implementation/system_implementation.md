# Chapter 6

# SYSTEM IMPLEMENTATION

Implementation is the stage in the project where the theoretical design is turned into a working system and is giving confidence on the new system or the uses that it will work efficiently and effectively. It involves careful planning. Investigation of the current system and constraints on implementation, design of methods to achieve the change over, and evaluation, of change over methods. A part from planning major task of preparing the implementation are education and training of users. The more complex system begins implemented, the more involved will be the system analysis and the design effort required just for implementation, on implementation coordinating committee based on policies o individual organization has been appointed. This focuses on the design and implementation of the library management system. It deals with the complete processes on building and implementation it. It focuses in the technical aspects of the system starting with identifying the necessary components and building the relevant relationship between or among them needed for the smooth and efficient operation of the system.

## 6.1 IMPLEMENTATION PLAN

Implementation includes all those activities that take place to covert from old system to new. At this stage the theoretical design is turned into a working system. The crucial stage in achieving a successful new system and giving confidence on the system for the users that will work efficiently and effectively. The implementation plan for **"EyeTrust"** involves several key phases, beginning with requirements gathering and analysis to define the platform's features and functionalities. This is followed by UI/UX design and frontend development using **HTML/CSS (for web) and Flutter (for mobile)** to create an intuitive user interface. Concurrently, backend development in **Python (Flask)**, along with database design and implementation using **SQLAlchemy/SQLite**, is undertaken to build the platform's core functionality and data management system. Integration of advanced security measures and thorough testing ensure the platform's reliability and user data protection. Finally, deployment on a scalable infrastructure and continuous monitoring and optimization ensure a seamless and secure user experience for collectors, enthusiasts, and investors worldwide. Throughout the process, collaboration between developers, designers, and stakeholders, along with adherence to project timelines and milestones, is maintained to achieve project objectives effectively.

## 6.2 IMPLEMENTATION PLAN PREPARATION

The implementation process begins with preparing a plan for the implementation of the system. In this plan, discussion has been made regarding the equipment, resources, and how to test activities of the application.

**For EyeTrust, the preparation involved:**

*   **Resource Allocation:** Setting up the development environment with VS Code, Android Studio for emulators, and Python virtual environments.
*   **Infrastructure Setup:** Configuring the Flask server locally (`localhost:5000`) and ensuring mobile devices could communicate via `10.0.2.2` (Android loopback).
*   **Testing Strategy:** Defining the scope for Unit Tests (backend logic) and User Acceptance Tests (frontend flows) as detailed in the Testing chapter.
*   **Dependency Management:** Utilizing `pubspec.yaml` for Flutter packages and `requirements.txt` for Python libraries to ensure consistent build environments across different developer machines.

## 6.3 EQUIPMENT ACQUISITION

In implementing the whole system, the project uses **Flutter** for the frontend, which compiles to native code for Android and iOS. For the web-based components, **HTML5 and CSS3** are used. The backend infrastructure is built on **Python**, and the database part is developed using **SQLite** for development flexibility, with readiness to deploy on **MySQL** for production environments.

## 6.4 PROGRAM CODE PREPARATION

One of the most important development activities is the coding of programs. The system flowchart is converted into modular programs (Widgets and Services in Flutter, Blueprints in Flask). They have to be compiled (or interpreted), tested, and debugged. The user requirements are achieved through building software keeping in mind their requirements, ensuring the final code actively reflects the design specifications.
