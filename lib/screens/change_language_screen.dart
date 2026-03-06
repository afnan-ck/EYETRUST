import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../config/app_theme.dart';

class ChangeLanguageScreen extends StatefulWidget {
  const ChangeLanguageScreen({Key? key}) : super(key: key);

  @override
  _ChangeLanguageScreenState createState() => _ChangeLanguageScreenState();
}

class _ChangeLanguageScreenState extends State<ChangeLanguageScreen> {
  bool _isLoading = true;

  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English (US)', 'nativeName': 'English'},
    {'code': 'hi', 'name': 'Hindi', 'nativeName': 'हिंदी'},
    {'code': 'ta', 'name': 'Tamil', 'nativeName': 'தமிழ்'},
    {'code': 'ml', 'name': 'Malayalam', 'nativeName': 'മലയാളം'},
    {'code': 'es', 'name': 'Spanish', 'nativeName': 'Español'},
    {'code': 'fr', 'name': 'French', 'nativeName': 'Français'},
  ];

  @override
  void initState() {
    super.initState();
    _loadLanguagePreference();
  }

  Future<void> _loadLanguagePreference() async {
    // No need to load manually, Provider handles it.
    // We just update the local state to reflect current provider state if needed,
    // but better to just use the provider state directly in build.
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveLanguagePreference(String code) async {
    final provider = Provider.of<LocaleProvider>(context, listen: false);
    await provider.setLocale(Locale(code));

    setState(() {
      _isLoading = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Language changed to ${_languages.firstWhere((l) => l['code'] == code)['name']}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Language'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: _languages.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final language = _languages[index];
                final currentCode =
                    Provider.of<LocaleProvider>(context).locale.languageCode;
                final isSelected = language['code'] == currentCode;

                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  title: Text(
                    language['name']!,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected
                          ? AppTheme.primaryColor
                          : AppTheme.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    language['nativeName']!,
                    style: TextStyle(
                      color: isSelected
                          ? AppTheme.primaryColor.withValues(alpha: 0.8)
                          : AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle,
                          color: AppTheme.primaryColor)
                      : const Icon(Icons.radio_button_unchecked,
                          color: Colors.grey),
                  onTap: () => _saveLanguagePreference(language['code']!),
                  tileColor: isSelected
                      ? AppTheme.primaryColor.withValues(alpha: 0.05)
                      : null,
                );
              },
            ),
    );
  }
}
