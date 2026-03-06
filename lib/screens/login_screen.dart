import 'package:affiliate_app/config/app_theme.dart';
import 'package:affiliate_app/config/api_config.dart';
import 'package:affiliate_app/screens/forgot_password_flow_screen.dart';
import 'package:affiliate_app/screens/signup_screen.dart';
import 'package:affiliate_app/services/auth_service.dart';
import 'package:affiliate_app/widgets/custom_app_bar.dart';
import 'package:affiliate_app/widgets/custom_text_field.dart';
import 'package:affiliate_app/widgets/social_login_button.dart';
import 'package:affiliate_app/widgets/identifier_input_field.dart';
import 'package:affiliate_app/screens/main_screen.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  // Controllers for form fields
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  // State
  IdentifierType _identifierType = IdentifierType.unknown;
  bool _isLoading = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_identifierController.text.trim().isEmpty) {
      _showSnackBar('Please enter your email or phone number', isError: true);
      return;
    }

    // Show loading state
    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare identifier based on detected type
      String identifier = _identifierController.text.trim();

      // Call AuthService to login
      await _authService.loginWithIdentifier(
        identifier: identifier,
        password: _passwordController.text,
      );

      // Success! Navigate to main screen
      if (mounted) {
        _showSnackBar('Login successful!', isError: false);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    } on ApiException catch (e) {
      // Connection error - show detailed dialog
      if (mounted && e.isConnectionError) {
        _showConnectionErrorDialog();
      } else if (mounted) {
        _showSnackBar(e.message, isError: true);
      }
    } catch (e) {
      // Check if it's a connection-related error message
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      if (mounted) {
        if (errorMsg.contains('connect') ||
            errorMsg.contains('timeout') ||
            errorMsg.contains('network')) {
          _showConnectionErrorDialog();
        } else {
          _showSnackBar(errorMsg, isError: true);
        }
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

  void _showConnectionErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.red),
            SizedBox(width: 8),
            Text('Connection Failed'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Unable to connect to the server.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Please ensure:'),
            const SizedBox(height: 8),
            const Text('1. The backend server is running'),
            const Text('2. You have network connectivity'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Run start_app.bat from the project folder to start the server.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleLogin(); // Retry
            },
            child: const Text('Retry'),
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
      appBar: const CustomAppBar(title: 'Login', showBackButton: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'Welcome Back',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                "Enter your credentials to continue",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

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
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const ForgotPasswordFlowScreen()));
                        },
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                  ),
                  child: const Text("Forgot password"),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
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
                      : const Text("Login"),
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
                      "Don't have an account? ",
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
                                          const SignupScreen()));
                            },
                      child: const Text('Sign Up'),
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
