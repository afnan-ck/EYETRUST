import os
from dotenv import load_dotenv

# Load .env file
load_dotenv()

print("=== SMTP Configuration ===")
print(f"SMTP_HOST: {os.environ.get('SMTP_HOST', 'NOT SET')}")
print(f"SMTP_PORT: {os.environ.get('SMTP_PORT', 'NOT SET')}")
print(f"SMTP_USER: {os.environ.get('SMTP_USER', 'NOT SET')}")
print(f"SMTP_PASSWORD: {'SET' if os.environ.get('SMTP_PASSWORD') else 'NOT SET'}")
print(f"EMAIL_FROM: {os.environ.get('EMAIL_FROM', 'NOT SET')}")

# Test sending
from email_utils import send_otp_email

print("\n=== Testing Email Send ===")
result = send_otp_email("afnanggg998@gmail.com", "123456", "password_reset")
print(f"Send result: {result}")
