import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/custom_app_bar.dart';
import 'login_screen.dart';
import 'settings_subscreens.dart';
import 'change_language_screen.dart';
import 'affiliate_program_screen.dart';
import 'rewards_dashboard_screen.dart';
import 'credibility_score_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await _authService.getUserProfile();
      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    }
  }

  Future<void> _showLogoutConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _logout();
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: const CustomAppBar(
        title: 'Settings',
        showBackButton: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                // Account Center
                _buildSectionHeader('ACCOUNT CENTER'),
                _buildListTile(
                  icon: Icons.person_outline,
                  title: 'Manage Account Details',
                  subtitle: 'Update name and password',
                  onTap: () => _navigateTo(
                      AccountDetailsScreen(userProfile: _userProfile)),
                ),
                _buildDivider(),
                _buildListTile(
                  icon: Icons.language,
                  title: 'Change Language',
                  subtitle: 'English (US)',
                  onTap: () => _navigateTo(const ChangeLanguageScreen()),
                ),

                const SizedBox(height: 24),

                // Monetization & Rewards (Preserved)
                _buildSectionHeader('MONETIZATION & REWARDS'),
                _buildListTile(
                  icon: Icons.star_outline,
                  title: 'Credibility Score',
                  subtitle: _userProfile?['credibility_score'] != null
                      ? '${(_userProfile!['credibility_score'] as num).toStringAsFixed(2)} / 1.00'
                      : 'Not calculated',
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user,
                            size: 16, color: Colors.blue.shade700),
                        const SizedBox(width: 4),
                        Text(
                          _userProfile?['credibility_score'] != null
                              ? (_userProfile!['credibility_score'] as num)
                                  .toStringAsFixed(1)
                              : '0.0',
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  onTap: () => _navigateTo(const CredibilityScoreScreen()),
                ),
                _buildDivider(),
                _buildListTile(
                  icon: Icons.business_center_outlined,
                  title: 'Affiliate Associate',
                  subtitle: _userProfile?['is_affiliate_associate'] == true
                      ? 'Active'
                      : 'Not enrolled',
                  onTap: () => _navigateTo(const AffiliateProgramScreen()),
                ),
                _buildDivider(),
                _buildListTile(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'App Rewards Balance',
                  subtitle: '\$0.00',
                  onTap: () => _navigateTo(const RewardsDashboardScreen()),
                ),

                const SizedBox(height: 24),

                // Security & Access
                _buildSectionHeader('SECURITY & ACCESS'),
                _buildListTile(
                  icon: Icons.security,
                  title: 'Sign-in and Security',
                  subtitle: 'MFA, Password history',
                  onTap: () => _navigateTo(
                      const PlaceholderScreen(title: 'Sign-in and Security')),
                ),
                _buildDivider(),
                _buildListTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Data Privacy',
                  subtitle: 'Manage your data',
                  onTap: () => _navigateTo(
                      const PlaceholderScreen(title: 'Data Privacy')),
                ),

                const SizedBox(height: 24),

                // Visibility & Data
                _buildSectionHeader('VISIBILITY & DATA'),
                _buildListTile(
                  icon: Icons.visibility_outlined,
                  title: 'Visibility',
                  subtitle: 'Profile visibility settings',
                  onTap: () =>
                      _navigateTo(const PlaceholderScreen(title: 'Visibility')),
                ),
                _buildDivider(),
                _buildListTile(
                  icon: Icons.description_outlined,
                  title: 'User Agreement',
                  subtitle: 'Terms of service',
                  onTap: () => _navigateTo(
                      const PlaceholderScreen(title: 'User Agreement')),
                ),

                const SizedBox(height: 24),

                // Policies & Support
                _buildSectionHeader('POLICIES & SUPPORT'),
                _buildListTile(
                  icon: Icons.gavel,
                  title: 'Legal and Policies',
                  subtitle: 'Privacy policy, Terms',
                  onTap: () => _navigateTo(
                      const PlaceholderScreen(title: 'Legal and Policies')),
                ),
                _buildDivider(),
                _buildListTile(
                  icon: Icons.rule,
                  title: 'Guidelines',
                  subtitle: 'Community guidelines',
                  onTap: () =>
                      _navigateTo(const PlaceholderScreen(title: 'Guidelines')),
                ),
                _buildDivider(),
                _buildListTile(
                  icon: Icons.help_outline,
                  title: 'Help Center',
                  subtitle: 'FAQs and support',
                  onTap: () => _navigateTo(
                      const PlaceholderScreen(title: 'Help Center')),
                ),
                _buildDivider(),
                _buildListTile(
                  icon: Icons.thumb_up_alt_outlined,
                  title: 'Rate App',
                  subtitle: 'Share your feedback',
                  onTap: () =>
                      _navigateTo(const PlaceholderScreen(title: 'Rate App')),
                ),

                const SizedBox(height: 32),

                // Sign Out
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ElevatedButton(
                    onPressed: _showLogoutConfirmation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Sign Out',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
                Center(
                  child: Text(
                    'EyeTrust v1.0.0',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Container(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: Colors.blue.shade700),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
        trailing:
            trailing ?? Icon(Icons.chevron_right, color: Colors.grey.shade400),
        onTap: onTap,
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      color: Colors.white,
      child: Divider(
        height: 1,
        indent: 56,
        color: Colors.grey.shade200,
      ),
    );
  }
}
