from PIL import Image, ImageDraw, ImageFont
import os

# Define the data
entities = [
    ("User", [
        "id (PK)", "phone_number", "country_code", "email", "email_verified",
        "password_hash", "display_name", "bio", "location", "photo_url",
        "credibility_score", "is_affiliate_associate", "is_admin",
        "upvotes", "downvotes", "purchase_verified", "flags",
        "phone_verified", "rewards_balance", "affiliate_ids"
    ]),
    ("Review", [
        "id (PK)", "user_id (FK)", "title", "text", "rating", "score",
        "product_name", "product_link", "affiliate_tag", "link_type",
        "timestamp", "helpful_count", "not_helpful_count", "comment_count",
        "media_urls", "media_types"
    ]),
    ("Comment", [
        "id (PK)", "review_id (FK)", "user_id (FK)", "text", "timestamp"
    ]),
    ("SavedReview", [
        "user_id (FK, PK)", "review_id (FK, PK)", "saved_at"
    ]),
    ("ReviewVote", [
        "user_id (FK, PK)", "review_id (FK, PK)", "vote_type"
    ]),
    ("Notification", [
        "id (PK)", "user_id (FK)", "type", "message", "is_read",
        "timestamp", "related_id"
    ]),
    ("LinkClick", [
        "id (PK)", "review_id (FK)", "reviewer_id (FK)", "timestamp",
        "ip", "link_type", "is_user_affiliate", "processed"
    ]),
    ("RewardTransaction", [
        "id (PK)", "user_id (FK)", "amount", "description", "timestamp"
    ]),
    ("OtpCode", [
        "id (PK)", "phone_number", "code", "purpose",
        "created_at", "expires_at", "used"
    ])
]

# Image Settings
PADDING = 20
COLUMN_WIDTH = 400
ROW_HEIGHT_PER_LINE = 25
HEADER_HEIGHT = 60
TITLE_HEIGHT = 50
BG_COLOR = (255, 255, 255)
TEXT_COLOR = (0, 0, 0)
HEADER_BG_COLOR = (230, 230, 230)
LINE_COLOR = (200, 200, 200)

# Calculate total height
total_lines = 0
for entity, attributes in entities:
    total_lines += 1 # Entity Name
    total_lines += len(attributes) # Attributes
    total_lines += 1 # Spacer

img_width = 1000  # Fixed width for now, split into columns if needed?
# Let's do a simple vertical list first to ensure readability.
# Actually, let's make it a grid of cards if possible, or just a clean list.
# A clean vertical list is safest.

img_height = TITLE_HEIGHT + (total_lines * ROW_HEIGHT_PER_LINE) + PADDING * 2

# Create Image
img = Image.new('RGB', (img_width, img_height), color=BG_COLOR)
d = ImageDraw.Draw(img)

# Try to load a font, fallback to default
try:
    # Try different common fonts
    font_path = "arial.ttf" 
    title_font = ImageFont.truetype(font_path, 32)
    header_font = ImageFont.truetype(font_path, 24)
    text_font = ImageFont.truetype(font_path, 18)
except IOError:
    # If standard fonts fail, use default (might be small/ugly but functional)
    print("Warning: Arial font not found, using default.")
    title_font = ImageFont.load_default()
    header_font = ImageFont.load_default()
    text_font = ImageFont.load_default()

# Draw Title
d.text((PADDING, PADDING), "Project Entities & Attributes", fill=TEXT_COLOR, font=title_font)

current_y = PADDING + TITLE_HEIGHT

for entity_name, attributes in entities:
    # Draw Entity Header Background
    d.rectangle(
        [PADDING, current_y, img_width - PADDING, current_y + ROW_HEIGHT_PER_LINE + 10], 
        fill=HEADER_BG_COLOR
    )
    # Draw Entity Name
    d.text((PADDING + 10, current_y + 5), entity_name, fill=(0, 0, 150), font=header_font)
    current_y += ROW_HEIGHT_PER_LINE + 10
    
    # Draw Attributes
    for attr in attributes:
        d.text((PADDING + 30, current_y), f"- {attr}", fill=TEXT_COLOR, font=text_font)
        current_y += ROW_HEIGHT_PER_LINE
    
    # Add Spacer
    current_y += 10
    d.line([PADDING, current_y, img_width - PADDING, current_y], fill=LINE_COLOR, width=1)
    current_y += 10

# Save
output_path = "c:/Users/Acer/affiliate_app/design_implementation/entity_attributes_list.png"
img.save(output_path)
print(f"Image saved to {os.path.abspath(output_path)}")
