import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
import os
import random
import string

# ============================================================================
# EMAIL CONFIGURATION
# ============================================================================
# For Brevo (free 300 emails/day):
#   1. Sign up at https://www.brevo.com (formerly Sendinblue)
#   2. Go to: SMTP & API > SMTP > Get Configuration
#   3. Copy your SMTP key (not API key)
#   4. Set environment variables below
#
# SMTP_HOST = 'smtp-relay.brevo.com'
# SMTP_PORT = 587
# SMTP_USER = 'your-brevo-login-email@example.com'
# SMTP_PASSWORD = 'your-smtp-key-here'
# EMAIL_FROM = 'noreply@eyetrust.app'
# ============================================================================

SMTP_HOST = os.environ.get('SMTP_HOST', 'smtp.gmail.com')
SMTP_PORT = int(os.environ.get('SMTP_PORT', 587))
SMTP_USER = os.environ.get('SMTP_USER', '')  # Your Brevo login email
SMTP_PASSWORD = os.environ.get('SMTP_PASSWORD', '')  # Your Brevo SMTP key
EMAIL_FROM = os.environ.get('EMAIL_FROM', 'noreply@eyetrust.app')

def generate_otp(length=6):
    """Generate a random 6-digit OTP code"""
    return ''.join(random.choices(string.digits, k=length))

def send_email(to_email, subject, html_body):
    """Send an email using SMTP"""
    if not SMTP_USER or not SMTP_PASSWORD:
        # If no SMTP configured, just print to console (dev mode)
        print("=" * 50)
        print(f"EMAIL TO: {to_email}")
        print(f"SUBJECT: {subject}")
        print(f"BODY: {html_body}")
        print("=" * 50)
        return True
    
    try:
        msg = MIMEMultipart('alternative')
        msg['Subject'] = subject
        msg['From'] = EMAIL_FROM
        msg['To'] = to_email
        
        html_part = MIMEText(html_body, 'html')
        msg.attach(html_part)
        
        # Use SSL for Gmail (more reliable)
        if 'gmail' in SMTP_HOST:
            with smtplib.SMTP_SSL(SMTP_HOST, 465) as server:
                server.login(SMTP_USER, SMTP_PASSWORD)
                server.sendmail(EMAIL_FROM, to_email, msg.as_string())
        else:
            with smtplib.SMTP(SMTP_HOST, SMTP_PORT) as server:
                server.starttls()
                server.login(SMTP_USER, SMTP_PASSWORD)
                server.sendmail(EMAIL_FROM, to_email, msg.as_string())
        
        print(f"Email sent successfully to {to_email}")
        return True
    except Exception as e:
        print(f"Email send failed: {e}")
        return False

def send_otp_email(to_email, otp_code, purpose='registration'):
    """Send OTP verification email"""
    if purpose == 'registration':
        subject = "Verify your EyeTrust account"
        body = f"""
        <html>
        <body style="font-family: Arial, sans-serif; padding: 20px;">
            <h2 style="color: #1976D2;">Welcome to EyeTrust!</h2>
            <p>Your verification code is:</p>
            <div style="background: #f5f5f5; padding: 20px; text-align: center; margin: 20px 0;">
                <h1 style="letter-spacing: 10px; margin: 0; color: #333;">{otp_code}</h1>
            </div>
            <p>This code expires in <strong>10 minutes</strong>.</p>
            <p>If you didn't request this, please ignore this email.</p>
            <hr>
            <p style="color: #999; font-size: 12px;">EyeTrust - Authentic Reviews Platform</p>
        </body>
        </html>
        """
    else:  # password_reset
        subject = "Reset your EyeTrust password"
        body = f"""
        <html>
        <body style="font-family: Arial, sans-serif; padding: 20px;">
            <h2 style="color: #1976D2;">Password Reset Request</h2>
            <p>Your password reset code is:</p>
            <div style="background: #f5f5f5; padding: 20px; text-align: center; margin: 20px 0;">
                <h1 style="letter-spacing: 10px; margin: 0; color: #333;">{otp_code}</h1>
            </div>
            <p>This code expires in <strong>10 minutes</strong>.</p>
            <p>If you didn't request this, please ignore this email.</p>
            <hr>
            <p style="color: #999; font-size: 12px;">EyeTrust - Authentic Reviews Platform</p>
        </body>
        </html>
        """
    
    return send_email(to_email, subject, body)
