from PIL import Image, ImageDraw, ImageFont
import os

def draw_chen_er():
    # Image setup
    width, height = 1000, 750
    bg_color = (255, 255, 255)
    line_color = (68, 68, 68)
    entity_color = (240, 240, 255)
    relationship_color = (245, 245, 255)
    attribute_color = (245, 245, 255)
    stroke_color = (138, 136, 184)
    text_color = (68, 68, 68)

    img = Image.new('RGB', (width, height), bg_color)
    draw = ImageDraw.Draw(img)
    
    # Try to load a font, otherwise use default
    try:
        font = ImageFont.truetype("arial.ttf", 20)
        font_small = ImageFont.truetype("arial.ttf", 16)
        font_bold = ImageFont.truetype("arialbd.ttf", 22)
    except:
        font = ImageFont.load_default()
        font_small = ImageFont.load_default()
        font_bold = ImageFont.load_default()

    def draw_entity(x, y, text):
        w, h = 120, 50
        rect = [x - w//2, y - h//2, x + w//2, y + h//2]
        draw.rectangle(rect, fill=entity_color, outline=stroke_color, width=2)
        draw.text((x, y), text, fill=text_color, font=font_bold, anchor="mm")

    def draw_relationship(x, y, text):
        w, h = 100, 60
        points = [
            (x, y - h//2),
            (x + w//2, y),
            (x, y + h//2),
            (x - w//2, y)
        ]
        draw.polygon(points, fill=relationship_color, outline=stroke_color, width=2)
        draw.text((x, y), text, fill=text_color, font=font, anchor="mm")

    def draw_attribute(x, y, text):
        w, h = 120, 40
        rect = [x - w//2, y - h//2, x + w//2, y + h//2]
        draw.ellipse(rect, fill=attribute_color, outline=stroke_color, width=1)
        draw.text((x, y), text, fill=text_color, font=font_small, anchor="mm")

    # Lines and Cardinalities
    # User -> Writes -> Review
    draw.line([(510, 125), (800, 125)], fill=line_color, width=2) # User to Writes (Horizontal)
    draw.line([(800, 125), (800, 225)], fill=line_color, width=2) # Writes to Review
    draw.text((540, 110), "1", fill=text_color, font=font_small)
    draw.text((810, 210), "N", fill=text_color, font=font_small)

    # User -> Posts -> Comment
    draw.line([(500, 125), (500, 555)], fill=line_color, width=2)
    draw.text((510, 160), "1", fill=text_color, font=font_small)
    draw.text((510, 540), "N", fill=text_color, font=font_small)

    # User -> Earns -> Transaction
    draw.line([(500, 125), (500, 325)], fill=line_color, width=2)
    draw.text((510, 160), "1", fill=text_color, font=font_small)
    draw.text((510, 310), "N", fill=text_color, font=font_small)

    # Review -> Has -> Comment
    draw.line([(800, 275), (800, 605)], fill=line_color, width=2)
    draw.line([(800, 605), (510, 605)], fill=line_color, width=2)
    draw.text((810, 310), "1", fill=text_color, font=font_small)
    draw.text((540, 590), "N", fill=text_color, font=font_small)

    # Draw Entities
    draw_entity(500, 125, "User")
    draw_entity(800, 250, "Review")
    draw_entity(800, 605, "Comment") # Moved down to avoid overlap
    draw_entity(500, 375, "Transaction")

    # Draw Relationships
    draw_relationship(800, 125, "Writes")
    draw_relationship(500, 250, "Earns")
    draw_relationship(500, 480, "Posts")
    draw_relationship(800, 480, "Has")

    # Draw Attributes
    # User
    draw_attribute(350, 60, "id")
    draw_line_to = (500, 125)
    draw.line([(350, 60), draw_line_to], fill=line_color, width=1)
    
    draw_attribute(470, 50, "display_name")
    draw.line([(470, 50), draw_line_to], fill=line_color, width=1)
    
    draw_attribute(600, 50, "email")
    draw.line([(600, 50), draw_line_to], fill=line_color, width=1)
    
    draw_attribute(730, 80, "credibility_score")
    draw.line([(730, 80), draw_line_to], fill=line_color, width=1)

    # Review
    draw_attribute(920, 200, "rating")
    draw.line([(920, 200), (800, 250)], fill=line_color, width=1)
    
    draw_attribute(920, 300, "product_link")
    draw.line([(920, 300), (800, 250)], fill=line_color, width=1)
    
    draw_attribute(680, 200, "id")
    draw.line([(680, 200), (800, 250)], fill=line_color, width=1)
    
    draw_attribute(680, 280, "text")
    draw.line([(680, 280), (800, 250)], fill=line_color, width=1)

    # Comment
    draw_attribute(350, 605, "id")
    draw.line([(350, 605), (440, 605)], fill=line_color, width=1)
    
    draw_attribute(450, 700, "text")
    draw.line([(450, 700), (500, 630)], fill=line_color, width=1)

    # Transaction
    draw_attribute(350, 375, "id")
    draw.line([(350, 375), (440, 375)], fill=line_color, width=1)
    
    draw_attribute(500, 305, "amount")
    draw.line([(500, 305), (500, 350)], fill=line_color, width=1)

    # Save
    save_path = "c:\\Users\\Acer\\affiliate_app\\er_diagram.png"
    img.save(save_path)
    print(f"ER Diagram saved to {save_path}")

if __name__ == "__main__":
    draw_chen_er()
