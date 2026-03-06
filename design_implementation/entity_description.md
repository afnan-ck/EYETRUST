# Project Entities and Attributes Description

The following document describes the key entities within the **EyeTrust** affiliate application database, detailing their purpose and associated attributes.

## 1. User
The **User** entity is central to the application, representing every registered individual on the platform. It stores authentication credentials, profile information, and activity metrics.
*   **Identification:** Each user is uniquely identified by an `id` and can log in via `phone_number` or `email`.
*   **Profile:** Users have a `display_name`, `bio`, `location`, and a `photo_url` for their avatar.
*   **Status:** The system tracks verification status through `email_verified` and `phone_verified` flags. An `is_admin` flag designates administrative privileges.
*   **Reputation:** A `credibility_score` (starting at 50) measures user trustworthiness, influenced by `upvotes`, `downvotes`, and `flags` received on their content.
*   **Affiliate:** Users can be affiliate associates (`is_affiliate_associate`) and track earnings in `rewards_balance`. Their own affiliate IDs are stored in `affiliate_ids`.

## 2. Review
The **Review** entity represents the core content of the platform where users share their experiences with products.
*   **core Content:** It contains the review `title`, detailed `text`, and a numeric `rating` (1-5 stars).
*   **Product Info:** Links the review to a specific item via `product_name` and `product_link`, with an associated `affiliate_tag`.
*   **Metadata:** Timestamps (`timestamp`) record when the review was posted. An AI-generated `score` helps in moderation and credibility assessment.
*   **Engagement:** It tracks social proof through `helpful_count`, `not_helpful_count`, and the number of comments (`comment_count`).
*   **Media:** Supports multimedia content through `media_urls` and `media_types`.

## 3. Comment
The **Comment** entity facilitates discussion, allowing users to reply to reviews.
*   **Association:** Each comment links a `user_id` (author) to a specific `review_id`.
*   **Content:** Contains the comment `text` and the `timestamp` of creation.

## 4. SavedReview
The **SavedReview** entity represents a "bookmark" action.
*   **Function:** It creates a record linking a `user_id` and a `review_id`, indicating the user has saved that review for later viewing, stored with a `saved_at` timestamp.

## 5. ReviewVote
The **ReviewVote** entity tracks user sentiment towards reviews.
*   **Function:** It records a specific `vote_type` (e.g., "Helpful" or "Not_Helpful") made by a `user_id` on a `review_id`, preventing duplicate voting.

## 6. Notification
The **Notification** entity alerts users to relevant interactions.
*   **Content:** Stores a `message` and `type` (e.g., "COMMENT", "VOTE") for a `user_id`.
*   **State:** Includes an `is_read` flag to track whether the user has seen the alert and a `timestamp` for sorting.

## 7. LinkClick
The **LinkClick** entity is crucial for analytics and monetization validation.
*   **Tracking:** Records every time a user clicks a product link (`link_type`), logging the `timestamp` and `ip` address.
*   **Affiliate Logic:** Tracks if the link used the reviewer's own affiliate tag (`is_user_affiliate`) and whether the click has been `processed` for potential rewards.

## 8. RewardTransaction
The **RewardTransaction** entity maintains a ledger of financial history for users.
*   **Financials:** Logs the `amount` (positive for earnings, negative for payouts) and a `description` of the event for a `user_id` at a specific `timestamp`.

## 9. OtpCode
The **OtpCode** entity manages secure authentication flows.
*   **Security:** Temporarily stores a verification `code` for a `phone_number` alongside its `purpose` (e.g., "registration", "password_reset").
*   **Lifecycle:** Includes `created_at` and `expires_at` timestamps, and a `used` flag to ensure codes are valid only once.
