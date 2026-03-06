import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../theme/theme.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final String? countryCode;
  final String? passwordHash;
  final String? displayName;
  final String purpose; // 'registration' or 'password_reset'
  final VoidCallback? onVerified;
  final String? devOtp; // DEV MODE: Pre-filled OTP for testing

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.countryCode,
    this.passwordHash,
    this.displayName,
    this.purpose = 'registration',
    this.onVerified,
    this.devOtp,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  bool _isResending = false;
  int _resendCooldown = 0;
  Timer? _timer;
  String? _errorMessage;
  String? _currentDevOtp; // Mutable dev OTP that updates on resend

  @override
  void initState() {
    super.initState();
    _currentDevOtp = widget.devOtp;
    _startResendCooldown();
    _autoFillOtp(widget.devOtp);
  }

  void _autoFillOtp(String? otp) {
    if (otp != null && otp.length == 6) {
      for (int i = 0; i < 6; i++) {
        _controllers[i].text = otp[i];
      }
    }
  }

  void _clearInputFields() {
    for (var controller in _controllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startResendCooldown() {
    _resendCooldown = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCooldown > 0) {
        setState(() => _resendCooldown--);
      } else {
        timer.cancel();
      }
    });
  }

  String get _otp => _controllers.map((c) => c.text).join();
  bool get _isOtpComplete => _otp.length == 6;

  String get _displayPhone {
    final phone = widget.phoneNumber;
    if (phone.length > 6) {
      return '${phone.substring(0, phone.length - 4)}****';
    }
    return phone;
  }

  Future<void> _verifyOtp() async {
    if (!_isOtpComplete) {
      setState(() => _errorMessage = 'Please enter all 6 digits');
      return;
    }

    // Clear error and show loading
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.buildUrl('/api/auth/verify-otp')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone_number': widget.phoneNumber,
          'country_code': widget.countryCode,
          'otp': _otp,
          'purpose': widget.purpose,
          'password_hash': widget.passwordHash,
          'display_name': widget.displayName,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          // IMMEDIATE CLEANUP: Hide OTP banner and dismiss keyboard first
          setState(() {
            _currentDevOtp = null; // Hide dev mode banner
            _isLoading = false;
          });

          // Dismiss keyboard
          FocusScope.of(context).unfocus();

          // Clear any existing OTP snackbars
          ScaffoldMessenger.of(context).clearSnackBars();

          // Small delay to ensure UI is clean before success message
          await Future.delayed(const Duration(milliseconds: 100));

          if (mounted) {
            final responseData = jsonDecode(response.body);

            // For password reset, include the OTP in the result
            if (widget.purpose == 'password_reset') {
              responseData['otp'] = _otp;
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(widget.purpose == 'registration'
                    ? 'Account created successfully!'
                    : 'OTP verified!'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
            widget.onVerified?.call();
            Navigator.pop(context, responseData);
          }
        }
      } else {
        final error = jsonDecode(response.body);
        setState(() {
          _errorMessage =
              error['description'] ?? error['message'] ?? 'Invalid OTP';
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendOtp() async {
    if (_resendCooldown > 0) return;

    // IMMEDIATELY clear error and input fields
    setState(() {
      _isResending = true;
      _errorMessage = null;
      _currentDevOtp = null;
    });
    _clearInputFields();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.buildUrl('/api/auth/resend-otp')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone_number': widget.phoneNumber,
          'country_code': widget.countryCode,
          'purpose': widget.purpose,
        }),
      );

      if (mounted) {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final newOtp = data['dev_otp'] as String?;

          setState(() => _currentDevOtp = newOtp);
          _autoFillOtp(newOtp);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      newOtp != null ? 'New OTP Sent: $newOtp' : 'New OTP sent',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 5),
              behavior: SnackBarBehavior.floating,
            ),
          );
          _startResendCooldown();
        } else {
          final error = jsonDecode(response.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error['message'] ?? 'Failed to resend'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.purpose == 'registration'
            ? 'Verify Phone'
            : 'Enter Reset Code'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Main content with AbsorbPointer for loading state
          AbsorbPointer(
            absorbing: _isLoading,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // DEV MODE BANNER
                    if (_currentDevOtp != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: Colors.deepPurple, width: 2),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.developer_mode,
                                color: Colors.deepPurple),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('DEV MODE',
                                      style: TextStyle(
                                          color: Colors.deepPurple,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12)),
                                  Text('OTP: $_currentDevOtp',
                                      style: const TextStyle(
                                          color: Colors.deepPurple,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                          letterSpacing: 4)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    const SizedBox(height: 20),
                    Icon(Icons.sms_outlined,
                        size: 80, color: AppTheme.primaryColor),
                    const SizedBox(height: 24),
                    const Text('Verification Code',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text('We sent a 6-digit code to\n$_displayPhone',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 16)),
                    const SizedBox(height: 40),

                    // OTP Fields
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(6, (i) => _buildOtpField(i)),
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(_errorMessage!,
                          style: const TextStyle(color: Colors.red)),
                    ],

                    const SizedBox(height: 32),

                    // Verify Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            (_isLoading || !_isOtpComplete) ? null : _verifyOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                            _isOtpComplete ? 'Verify' : 'Enter 6 digits',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Resend Button
                    TextButton(
                      onPressed: _resendCooldown > 0 || _isResending
                          ? null
                          : _resendOtp,
                      child: _isResending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(
                              _resendCooldown > 0
                                  ? 'Resend code in ${_resendCooldown}s'
                                  : "Didn't receive code? Resend",
                              style: TextStyle(
                                  color: _resendCooldown > 0
                                      ? Colors.grey
                                      : AppTheme.primaryColor),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // LOADING OVERLAY
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Verifying...',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOtpField(int index) {
    return SizedBox(
      width: 48,
      height: 56,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.primaryColor, width: 2)),
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) {
          if (_errorMessage != null) setState(() => _errorMessage = null);
          if (value.isNotEmpty && index < 5)
            _focusNodes[index + 1].requestFocus();
          if (value.isEmpty && index > 0) _focusNodes[index - 1].requestFocus();
          setState(() {});
          if (_isOtpComplete) _verifyOtp();
        },
      ),
    );
  }
}
