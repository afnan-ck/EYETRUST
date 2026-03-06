# Entity-Relationship (E-R) Diagram

This document provide a detailed explanation of the system's data architecture as represented in the E-R diagram.

## 1. Professional E-R Diagram (Chen Notation)

> [!TIP]
> **Recommended Viewing:** For a high-quality, interactive, and downloadable version of the E-R diagram, please open the professional version:
> **[View Professional E-R Diagram (HTML)](file:///c:/Users/Acer/affiliate_app/er_diagram_pro.html)**

![E-R Diagram (Professional)](file:///c:/Users/Acer/affiliate_app/er_diagram_pro.html)

*Note: The professional version above follows strict Chen notation (Diamonds for relationships, Ovals for attributes) as requested. You can download it as a PDF or SVG directly from the HTML page.*

---

## 2. Detailed Explanation

The E-R diagram uses standard Chen notation (Rectangles for Entities, Diamonds for Relationships, and Ovals for Attributes) to map the project's database architecture.

### 2.1 Entities and Attributes
- **User**: The central entity representing a platform participant.
    - `id`: (Primary Key) Unique identifier for the user.
    - `display_name`: The name shown to the community.
    - `email`: User's electronic mail address.
    - `credibility_score`: A dynamic value (0-100) based on community trust.
- **Review**: Represents product feedback posted by users.
    - `id`: Unique identifier for the review.
    - `text`: The textual content of the review.
    - `rating`: Numerical score given to the product.
    - `product_link`: The affiliate-enabled link for the product.
- **Comment**: Feedback given by users on existing reviews.
    - `id`: Unique identifier for the comment.
    - `text`: The content of the comment.
- **Transaction**: Records of rewards earned by users.
    - `id`: Unique identifier for the transaction.
    - `amount`: The monetary value earned (commission).

### 2.2 Relationships and Cardinality
- **Writes (User → Review)**: A `1:N` relationship. One user can write multiple reviews, but each review is written by exactly one user.
- **Posts (User → Comment)**: A `1:N` relationship. One user can post multiple comments.
- **Earns (User → Transaction)**: A `1:N` relationship. One user can earn multiple reward transactions through affiliate clicks.
- **Has (Review → Comment)**: A `1:N` relationship. A single review can have many comments, but each comment belongs specifically to one review.

### 2.3 Model Alignment
This diagram strictly aligns with the programmatic implementation in `backend/db_models.py`, ensuring that the logical design matches the physical database schema.
