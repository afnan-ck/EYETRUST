import 'package:flutter/material.dart';
import '../services/auth_service.dart'; // For updateProfile
import '../services/affiliate_service.dart';
import '../theme/theme.dart';

class AffiliateProgramScreen extends StatefulWidget {
  const AffiliateProgramScreen({super.key});

  @override
  State<AffiliateProgramScreen> createState() => _AffiliateProgramScreenState();
}

class _AffiliateProgramScreenState extends State<AffiliateProgramScreen> {
  final AuthService _authService = AuthService();
  final AffiliateService _affiliateService = AffiliateService();

  bool _isLoading = true;
  bool _isAssociate = false;

  final TextEditingController _amazonTagController = TextEditingController();
  // Add other controllers as needed

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    setState(() => _isLoading = true);
    try {
      final user = await _authService.getUserProfile();
      setState(() {
        _isAssociate = user['is_affiliate_associate'] == true;
        if (_isAssociate && user['affiliate_ids'] != null) {
          _amazonTagController.text = user['affiliate_ids']['amazon'] ?? '';
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _joinProgram() async {
    setState(() => _isLoading = true);
    try {
      await _affiliateService.joinAffiliateProgram();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Welcome to the Affiliate Program!')),
        );
      }
      _loadStatus(); // Reload to update UI
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isLoading = true);
    try {
      final ids = {
        'amazon': _amazonTagController.text.trim(),
      };

      await _authService.updateProfile(affiliateIds: ids);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully')),
        );
      }
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Affiliate Associate'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_isAssociate) ...[
                    _buildPromoSection(),
                  ] else ...[
                    _buildSettingsSection(),
                  ]
                ],
              ),
            ),
    );
  }

  Widget _buildPromoSection() {
    return Column(
      children: [
        const Icon(Icons.monetization_on_outlined,
            size: 80, color: AppTheme.primaryColor),
        const SizedBox(height: 24),
        const Text(
          'Become an Affiliate Associate',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        const Text(
          'Join our program to monetize your content. Add your own affiliate tags (Amazon, etc.) to products you review, and keep the commissions!',
          style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _joinProgram,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Join Program',
                style: TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'You are an active Affiliate Associate.',
                  style: TextStyle(
                      color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Affiliate Configuration',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter your personal affiliate IDs below. These will be automatically applied to product links in your reviews.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _amazonTagController,
          decoration: InputDecoration(
            labelText: 'Amazon Associate Tag',
            hintText: 'e.g., yourtag-20',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.shopping_cart_outlined),
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _saveSettings,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Save Settings',
                style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
