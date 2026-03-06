from PIL import Image, ImageDraw
import sys

def remove_background(input_path, output_path):
    try:
        img = Image.open(input_path).convert("RGBA")
        width, height = img.size
        
        # Create a mask initialized to fully opaque (255)
        # We will use floodfill to start from corners and mark background as 0 (transparent)
        # However, PIL's floodfill fills with color. 
        # So alternatives:
        # 1. ImageDraw.floodfill to fill background with distinct color (e.g. transparent 0,0,0,0)
        # Tolerance is the tricky part. PIL floodfill has 'thresh' parameter.
        
        # Let's try filling from 4 corners with transparency
        # and a tolerance. The background is a gradient, so a single floodfill might not catch all.
        # But if the gradient is smooth, a high enough tolerance might work, OR multiple fills.
        
        # Actually, let's just use the top-left color as seed.
        # And maybe sample a few points along the edges.
        
        # Since I can't see the result recursively, I'll try a generous tolerance of 15% (approx 40-50 in 0-255 range).
        
        ImageDraw.floodfill(img, (0, 0), (0, 0, 0, 0), thresh=50)
        ImageDraw.floodfill(img, (width-1, 0), (0, 0, 0, 0), thresh=50)
        ImageDraw.floodfill(img, (0, height-1), (0, 0, 0, 0), thresh=50)
        ImageDraw.floodfill(img, (width-1, height-1), (0, 0, 0, 0), thresh=50)
        
        # Save as PNG
        img.save(output_path, "PNG")
        print(f"Successfully processed {input_path} to {output_path}")
    except Exception as e:
        print(f"Error processing image: {e}")
        sys.exit(1)

if __name__ == "__main__":
    input_file = r"c:\Users\Acer\affiliate_app\assets\images\onboarding_automation.png"
    output_file = r"c:\Users\Acer\affiliate_app\assets\images\onboarding_automation_processed.png"
    remove_background(input_file, output_file)
