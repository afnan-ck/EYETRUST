"""
SMS OTP Utility Module using Twilio

SMS Configuration using Twilio:
  1. Sign up at https://www.twilio.com/console
  2. Get your Account SID and Auth Token
  3. Get a Twilio phone number
  4. Set environment variables:
     - TWILIO_ACCOUNT_SID=your_account_sid
     - TWILIO_AUTH_TOKEN=your_auth_token
     - TWILIO_PHONE_NUMBER=+1234567890
"""

import os
import random
import string

# Twilio Configuration
TWILIO_ACCOUNT_SID = os.environ.get('TWILIO_ACCOUNT_SID', '')
TWILIO_AUTH_TOKEN = os.environ.get('TWILIO_AUTH_TOKEN', '')
TWILIO_PHONE_NUMBER = os.environ.get('TWILIO_PHONE_NUMBER', '')


def generate_otp(length=6):
    """Generate a random 6-digit OTP code"""
    return ''.join(random.choices(string.digits, k=length))


def format_phone_number(country_code: str, phone_number: str) -> str:
    """Format phone number with country code for Twilio"""
    if not phone_number:
        return ''
    
    # If phone already starts with +, use normalize instead
    if phone_number.strip().startswith('+'):
        return normalize_phone_number(phone_number, country_code)
    
    # Remove any spaces, dashes, brackets
    phone_clean = ''.join(filter(str.isdigit, phone_number))
    country_clean = country_code.strip()
    
    # Ensure country code starts with +
    if not country_clean.startswith('+'):
        country_clean = '+' + country_clean
    
    # Get country digits to check for duplication
    country_digits = ''.join(filter(str.isdigit, country_clean))
    
    # If phone already starts with country digits, don't duplicate
    if phone_clean.startswith(country_digits) and len(phone_clean) > len(country_digits):
        return f"+{phone_clean}"
    
    return f"{country_clean}{phone_clean}"


def normalize_phone_number(phone_input: str, default_country: str = '+91') -> str:
    """
    Normalize any phone input to a consistent format: +[country][digits]
    
    Handles:
    - +919876543210 -> +919876543210
    - 9876543210 -> +919876543210
    - (98) 76-54 32 10 -> +919876543210
    - 0091 9876543210 -> +919876543210
    """
    if not phone_input:
        return ''
    
    # Strip all non-digits except leading +
    has_plus = phone_input.strip().startswith('+')
    digits_only = ''.join(filter(str.isdigit, phone_input))
    
    if not digits_only:
        return ''
    
    # If started with + or has 00, it likely has country code
    if has_plus or digits_only.startswith('00'):
        # Remove leading 00 if present
        if digits_only.startswith('00'):
            digits_only = digits_only[2:]
        return f"+{digits_only}"
    
    # Check if it already starts with country code digits (91 for India)
    default_digits = ''.join(filter(str.isdigit, default_country))
    if digits_only.startswith(default_digits) and len(digits_only) > 10:
        return f"+{digits_only}"
    
    # Otherwise, prepend default country code
    return f"{default_country}{digits_only}"


def send_sms(to_phone: str, message: str) -> bool:
    """
    Send an SMS using Twilio.
    
    Args:
        to_phone: Full phone number with country code (e.g., +919876543210)
        message: The SMS message to send
    
    Returns:
        bool: True if sent successfully, False otherwise
    """
    if not TWILIO_ACCOUNT_SID or not TWILIO_AUTH_TOKEN:
        # Dev mode - print to console
        print("=" * 50)
        print("SMS (DEV MODE - No Twilio credentials configured)")
        print(f"TO: {to_phone}")
        print(f"MESSAGE: {message}")
        print("=" * 50)
        return True
    
    try:
        from twilio.rest import Client
        client = Client(TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN)
        
        client.messages.create(
            body=message,
            from_=TWILIO_PHONE_NUMBER,
            to=to_phone
        )
        print(f"SMS sent successfully to {to_phone}")
        return True
    except ImportError:
        print("Twilio package not installed. Run: pip install twilio")
        # Fallback to dev mode
        print(f"[DEV] SMS TO: {to_phone} | MESSAGE: {message}")
        return True
    except Exception as e:
        print(f"SMS send failed: {e}")
        return False


def send_otp_sms(country_code: str, phone_number: str, otp_code: str, purpose: str = 'registration') -> bool:
    """
    Send OTP verification SMS.
    
    Args:
        country_code: Country code (e.g., '+91')
        phone_number: Phone number without country code
        otp_code: The 6-digit OTP code
        purpose: 'registration' or 'password_reset'
    
    Returns:
        bool: True if sent successfully
    """
    full_phone = format_phone_number(country_code, phone_number)
    
    if purpose == 'registration':
        message = f"EyeTrust: Your verification code is {otp_code}. Valid for 10 minutes. Do not share this code."
    else:
        message = f"EyeTrust: Your password reset code is {otp_code}. Valid for 10 minutes. Do not share this code."
    
    return send_sms(full_phone, message)
