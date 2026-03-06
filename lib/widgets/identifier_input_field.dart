import 'dart:async';
import 'package:flutter/material.dart';

/// Enum to represent the type of identifier being entered
enum IdentifierType { email, phone, unknown }

/// A smart input field that auto-detects whether the user is entering
/// an email address or phone number, and adjusts the UI accordingly.
///
/// Uses debounced detection to prevent lag and focus issues.
class IdentifierInputField extends StatefulWidget {
  final TextEditingController controller;
  final Function(String identifier, IdentifierType type)? onChanged;
  final bool enabled;
  final String? Function(String?)? validator;

  const IdentifierInputField({
    super.key,
    required this.controller,
    this.onChanged,
    this.enabled = true,
    this.validator,
  });

  @override
  State<IdentifierInputField> createState() => _IdentifierInputFieldState();
}

class _IdentifierInputFieldState extends State<IdentifierInputField> {
  IdentifierType _currentType = IdentifierType.unknown;
  final FocusNode _focusNode = FocusNode();
  Timer? _debounceTimer;

  // Track if we've already detected type to avoid re-detection
  bool _typeDetected = false;

  @override
  void initState() {
    super.initState();
    // Use listener for debounced detection
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _debounceTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = widget.controller.text;

    // Notify parent of every change with current type
    widget.onChanged?.call(text, _currentType);

    // Skip detection if already detected (reduces rebuilds)
    if (_typeDetected && text.isNotEmpty) {
      return;
    }

    // Reset if empty
    if (text.isEmpty) {
      _typeDetected = false;
      if (_currentType != IdentifierType.unknown) {
        setState(() => _currentType = IdentifierType.unknown);
      }
      return;
    }

    // DEBOUNCE: Wait 300ms before detecting type
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _detectType(text);
    });

    // EARLY DETECTION: Detect immediately if @ found (definitive email)
    if (text.contains('@') && _currentType != IdentifierType.email) {
      _debounceTimer?.cancel();
      _setType(IdentifierType.email);
    }
  }

  void _detectType(String text) {
    // Wait for at least 5 characters before making a decision
    if (text.length < 5) return;

    IdentifierType detectedType;

    if (text.contains('@')) {
      detectedType = IdentifierType.email;
    } else if (_isLikelyPhone(text)) {
      detectedType = IdentifierType.phone;
    } else {
      detectedType = IdentifierType.unknown;
    }

    _setType(detectedType);
  }

  bool _isLikelyPhone(String text) {
    // Must be mostly digits (allow +, -, spaces, parens)
    final digitsOnly = text.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    if (digitsOnly.isEmpty) return false;

    // Check if 80%+ are digits
    final digitCount = digitsOnly.replaceAll(RegExp(r'[^0-9]'), '').length;
    return digitCount / digitsOnly.length >= 0.8;
  }

  void _setType(IdentifierType type) {
    if (_currentType != type) {
      _typeDetected = type != IdentifierType.unknown;

      // Preserve cursor position
      final cursorPos = widget.controller.selection.baseOffset;

      setState(() => _currentType = type);

      // Restore cursor after setState
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.controller.text.isNotEmpty && _focusNode.hasFocus) {
          final safePos = cursorPos.clamp(0, widget.controller.text.length);
          widget.controller.selection =
              TextSelection.collapsed(offset: safePos);
        }
      });

      widget.onChanged?.call(widget.controller.text, type);
    }
  }

  IconData get _prefixIcon {
    switch (_currentType) {
      case IdentifierType.email:
        return Icons.email_outlined;
      case IdentifierType.phone:
        return Icons.phone_outlined;
      case IdentifierType.unknown:
        return Icons.person_outline;
    }
  }

  String get _hintText {
    switch (_currentType) {
      case IdentifierType.email:
        return 'Enter your email';
      case IdentifierType.phone:
        return 'Enter your phone number';
      case IdentifierType.unknown:
        return 'Email or Phone Number';
    }
  }

  Color get _iconColor {
    switch (_currentType) {
      case IdentifierType.email:
        return Colors.blue;
      case IdentifierType.phone:
        return Colors.green;
      case IdentifierType.unknown:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    // IMPORTANT: Single TextFormField - only decoration changes, not the widget itself
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        enabled: widget.enabled,
        // Keep as text to prevent keyboard flicker
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.next,
        autocorrect: false,
        enableSuggestions: false,
        validator: widget.validator,
        decoration: InputDecoration(
          hintText: _hintText,
          prefixIcon: Icon(_prefixIcon, color: _iconColor),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          // Type indicator badge (only shown when detected)
          suffixIcon: _currentType != IdentifierType.unknown
              ? Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _currentType == IdentifierType.email
                          ? Colors.blue.withValues(alpha: 0.1)
                          : Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _currentType == IdentifierType.email ? 'Email' : 'Phone',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: _currentType == IdentifierType.email
                            ? Colors.blue
                            : Colors.green,
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// Extension to get the identifier type from a string
extension IdentifierTypeExtension on String {
  IdentifierType get identifierType {
    if (contains('@')) return IdentifierType.email;
    final digitsOnly = replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length >= 6) return IdentifierType.phone;
    return IdentifierType.unknown;
  }
}
