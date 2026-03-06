import filetype
from rembg import remove, new_session
from PIL import Image
import io

def refine_background(input_path, output_path):
    try:
        # Load the image
        with open(input_path, 'rb') as i:
            input_image = i.read()
        
        # Create a session with the isnet-general-use model
        # This model is generally better at segmentation than u2net
        session = new_session("isnet-general-use")
        
        # Remove background
        # alpha_matting can help with edges but might be slow or add noise if parameters aren't tuned. 
        # let's try standard removal first with the better model.
        output_image = remove(input_image, session=session)
        
        # Save the result
        with open(output_path, 'wb') as o:
            o.write(output_image)
            
        print(f"Successfully processed {input_path} to {output_path}")
    except Exception as e:
        print(f"Error processing image: {e}")

if __name__ == "__main__":
    input_file = r"c:\Users\Acer\affiliate_app\assets\images\onboarding_automation.png"
    output_file = r"c:\Users\Acer\affiliate_app\assets\images\onboarding_automation_refined.png"
    refine_background(input_file, output_file)
