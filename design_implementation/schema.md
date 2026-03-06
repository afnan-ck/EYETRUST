# Entity Relationship Diagram

```mermaid
classDiagram
    class User {
        +Integer id
        +String display_name
        +String email
        +String phone_number
        +String country_code
        +String password_hash
        +String bio
        +String location
        +String photo_url
        +Integer credibility_score
        +Boolean is_affiliate_associate
        +Boolean is_admin
        +Boolean email_verified
        +Boolean phone_verified
        +Integer upvotes
        +Integer downvotes
        +Float rewards_balance
        +JSON affiliate_ids
    }

    class Review {
        +Integer id
        +Integer user_id
        +String title
        +Text text
        +Float rating
        +Float score
        +String product_name
        +String product_link
        +String affiliate_tag
        +String link_type
        +Float timestamp
        +Integer helpful_count
        +Integer comment_count
        +JSON media_urls
    }

    class Comment {
        +Integer id
        +Integer review_id
        +Integer user_id
        +Text text
        +Float timestamp
    }

    class SavedReview {
        +Integer user_id
        +Integer review_id
        +Float saved_at
    }

    class ReviewVote {
        +Integer user_id
        +Integer review_id
        +String vote_type
    }

    class Notification {
        +Integer id
        +Integer user_id
        +String type
        +String message
        +Boolean is_read
        +Float timestamp
        +Integer related_id
    }

    class LinkClick {
        +Integer id
        +Integer review_id
        +Integer reviewer_id
        +Float timestamp
        +String ip
        +String link_type
        +Boolean is_user_affiliate
        +Boolean processed
    }

    class RewardTransaction {
        +Integer id
        +Integer user_id
        +Float amount
        +String description
        +Float timestamp
    }

    class OtpCode {
        +Integer id
        +String phone_number
        +String code
        +String purpose
        +Float expires_at
        +Boolean used
    }

    User "1" --> "*" Review : writes
    User "1" --> "*" Comment : writes
    User "1" --> "*" SavedReview : saves
    User "1" --> "*" ReviewVote : votes
    User "1" --> "*" Notification : receives
    User "1" --> "*" RewardTransaction : has
    Review "1" --> "*" Comment : has
    Review "1" --> "*" ReviewVote : has
    Review "1" --> "*" LinkClick : generates
```
