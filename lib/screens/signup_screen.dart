import 'package:affiliate_app/screens/login_screen.dart';
import 'package:affiliate_app/screens/otp_verification_screen.dart';
import 'package:affiliate_app/services/auth_service.dart';
import 'package:affiliate_app/widgets/custom_app_bar.dart';
import 'package:affiliate_app/widgets/custom_text_field.dart';
import 'package:affiliate_app/widgets/social_login_button.dart';
import 'package:affiliate_app/widgets/identifier_input_field.dart';
import 'package:affiliate_app/screens/main_screen.dart';
import 'package:flutter/material.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  // Controllers for form fields
  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // State
  IdentifierType _identifierType = IdentifierType.unknown;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_identifierController.text.trim().isEmpty) {
      _showSnackBar('Please enter your email or phone number', isError: true);
      return;
    }

    // Check if passwords match
    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar('Passwords do not match', isError: true);
      return;
    }

    // Show loading state
    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare identifier
      String identifier = _identifierController.text.trim();
      String countryCode = '+91';

      // Call AuthService to register
      final result = await _authService.registerWithIdentifier(
        identifier: identifier,
        password: _passwordController.text,
        displayName: _nameController.text.trim(),
        countryCode: countryCode,
      );

      if (mounted) {
        if (result['requires_verification'] == true) {
          // DEV MODE: Show OTP code in SnackBar if available
          final devOtp = result['dev_otp'];
          if (devOtp != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.developer_mode, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'DEV MODE - OTP: $devOtp',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                backgroundColor: Colors.deepPurple,
                duration: const Duration(seconds: 10),
                behavior: SnackBarBehavior.floating,
                action: SnackBarAction(
                  label: 'COPY',
                  textColor: Colors.white,
                  onPressed: () {
                    // Copy to clipboard would go here
                  },
                ),
              ),
            );
          }

          // Phone registration - Navigate to OTP verification screen
          final otpResult = await Navigator.push<Map<String, dynamic>>(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationScreen(
                phoneNumber: result['phone_number'],
                countryCode: result['country_code'],
                passwordHash: result['password_hash'],
                displayName: result['display_name'],
                purpose: 'registration',
                devOtp: devOtp, // Pass OTP for auto-fill in dev mode
              ),
            ),
          );

          if (otpResult != null && otpResult['token'] != null) {
            _showSnackBar('Account created successfully!', isError: false);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const MainScreen()),
            );
          }
        } else if (result['token'] != null) {
          // Email registration - Show success with unverified notice
          final emailVerified = result['email_verified'] ?? false;

          if (!emailVerified) {
            _showUnverifiedEmailDialog();
          } else {
            _showSnackBar('Account created successfully!', isError: false);
          }

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
        }
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        _showSnackBar(e.toString().replaceAll('Exception: ', ''),
            isError: true);
      }
    } finally {
      // Hide loading state
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showUnverifiedEmailDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.email_outlined, color: Colors.orange),
            SizedBox(width: 8),
            Text('Verify Your Email'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your account has been created!',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              'Please check your email and click the verification link to unlock all features.',
            ),
            SizedBox(height: 8),
            Text(
              'You can continue to use the app while unverified.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Create Account', showBackButton: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'Create your account',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                "Sign up to start your journey",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _nameController,
                label: "Full Name",
                prefixicon: Icons.person_outline,
                keyboardType: TextInputType.text,
                enabled: !_isLoading,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  if (value.length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Smart Identifier Input (Email or Phone)
              IdentifierInputField(
                controller: _identifierController,
                enabled: !_isLoading,
                onChanged: (identifier, type) {
                  setState(() {
                    _identifierType = type;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email or phone number';
                  }
                  return null;
                },
              ),

              // Show hint based on detected type
              if (_identifierType != IdentifierType.unknown)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    _identifierType == IdentifierType.email
                        ? '📧 You can login immediately after registration'
                        : '📱 OTP verification will be sent to your phone',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),

              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                label: "Password",
                prefixicon: Icons.lock_outline,
                keyboardType: TextInputType.visiblePassword,
                isPassword: true,
                enabled: !_isLoading,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your Password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _confirmPasswordController,
                label: "Confirm Password",
                prefixicon: Icons.lock_outline,
                keyboardType: TextInputType.visiblePassword,
                isPassword: true,
                enabled: !_isLoading,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your Password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignup,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text("Create Account"),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  "Or continue with",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SocialLoginButton(
                      text: "Google",
                      iconPath: 'assets/icons/google.png',
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SocialLoginButton(
                      text: "Apple",
                      iconPath: 'assets/icons/apple.png',
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const LoginScreen()));
                            },
                      child: const Text('Login'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
