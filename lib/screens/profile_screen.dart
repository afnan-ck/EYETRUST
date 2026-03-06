import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../services/auth_service.dart';
import 'admin_dashboard_screen.dart';
import '../services/review_service.dart';
import '../models/review_model.dart';
import '../widgets/review_card.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import 'settings_screen.dart';
import 'login_screen.dart';
import 'PostReviewScreen.dart';
import 'edit_profile_screen.dart';
import 'package:share_plus/share_plus.dart';

class ProfileScreen extends StatefulWidget {
  final int? userId;
  const ProfileScreen({Key? key, this.userId}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;
  List<ReviewModel> _userReviews = [];
  bool _reviewsLoading = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await _authService.getUserProfile();
      final isAdmin = await _authService.isAdmin;
      // If a specific userId is provided, fetch that user's profile via a new service method (to be added later)
      // For now, we use the logged-in user's profile.
      setState(() {
        _userProfile = profile;
        _isAdmin = isAdmin;
        _isLoading = false;
      });
      await _loadUserReviews();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadUserReviews() async {
    try {
      final userId = _userProfile?['id'];
      if (userId == null) {
        setState(() {
          _reviewsLoading = false;
        });
        return;
      }

      final userReviews = await ReviewService.fetchUserReviews(userId);
      setState(() {
        _userReviews = userReviews;
        _reviewsLoading = false;
      });
    } catch (e) {
      print('Error loading user reviews: $e');
      setState(() {
        _reviewsLoading = false;
      });
    }
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String value,
    required Color backgroundColor,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: iconColor.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: isDestructive
                    ? AppTheme.error.withValues(alpha: .1)
                    : color.withValues(alpha: 0.1),
              ),
              child: Icon(
                icon,
                color: isDestructive ? AppTheme.error : color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color:
                          isDestructive ? AppTheme.error : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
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
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Stack(
                children: [
                  // Header gradient
                  Container(
                    height: MediaQuery.of(context).size.height * 0.3,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppTheme.primaryGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(35),
                        bottomRight: Radius.circular(35),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -50,
                          right: -50,
                          child: Container(
                            height: 150,
                            width: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 48,
                          left: 16,
                          right: 16,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                Provider.of<LocaleProvider>(context)
                                    .translate('Profile'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24,
                                  color: Colors.white,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const EditProfileScreen(),
                                        ),
                                      );
                                      if (result == true) {
                                        _loadUserProfile();
                                      }
                                    },
                                    icon: const Icon(Icons.edit,
                                        color: Colors.white),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      if (_userProfile != null) {
                                        final userId = _userProfile!['id'];
                                        final name =
                                            _userProfile!['display_name'];
                                        final score =
                                            _userProfile!['credibility_score'];
                                        Share.share(
                                          'Check out $name\'s profile on EyeTrust! Credibility Score: $score. https://eyetrust.app/user/$userId',
                                          subject: 'EyeTrust Profile: $name',
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.share,
                                        color: Colors.white),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const SettingsScreen(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.settings,
                                        color: Colors.white),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Center(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).size.height * 0.15,
                      ),
                      child: Column(
                        children: [
                          // Profile Card
                          Container(
                            width: MediaQuery.of(context).size.width / 1.5,
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Photo
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                        color: Colors.white, width: 3),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: _userProfile?['photo_url'] != null &&
                                          _userProfile!['photo_url']
                                              .toString()
                                              .isNotEmpty
                                      ? CircleAvatar(
                                          backgroundImage: NetworkImage(
                                              _userProfile!['photo_url']),
                                          backgroundColor: Colors.transparent,
                                        )
                                      : Icon(Icons.person,
                                          size: 60,
                                          color: Colors.blue.shade300),
                                ),
                                const SizedBox(height: 16),
                                // Name
                                Text(
                                  _userProfile?['display_name'] ?? 'User',
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimary),
                                ),
                                if (_userProfile?['location'] != null &&
                                    _userProfile!['location']
                                        .toString()
                                        .isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.location_on,
                                            size: 14,
                                            color: AppTheme.textSecondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          _userProfile!['location'],
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: AppTheme.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (_userProfile?['bio'] != null &&
                                    _userProfile!['bio'].toString().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      _userProfile!['bio'],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          color: AppTheme.textSecondary),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  _userProfile?['email'] ?? '',
                                  style: const TextStyle(
                                      fontSize: 14,
                                      color: AppTheme.textSecondary),
                                ),
                                const SizedBox(height: 16),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Stats Cards
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Row(
                              children: [
                                _buildActionCard(
                                  icon: Icons.rate_review_outlined,
                                  title: 'Reviews',
                                  value: (_userProfile?['review_count'] ?? '0')
                                      .toString(),
                                  backgroundColor: Colors.blue.shade50,
                                  iconColor: AppTheme.primaryColor,
                                ),
                                const SizedBox(width: 12),
                                _buildActionCard(
                                  icon: Icons.verified_user,
                                  title: 'Helpful',
                                  value:
                                      (_userProfile?['total_helpful_votes'] ??
                                              0)
                                          .toString(),
                                  backgroundColor: Colors.pink.shade50,
                                  iconColor: Colors.pink,
                                ),
                                const SizedBox(width: 12),
                                _buildActionCard(
                                  icon: Icons.account_balance_wallet_outlined,
                                  title: 'Earnings',
                                  value: '\$0',
                                  backgroundColor: Colors.green.shade50,
                                  iconColor: Colors.green,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Menu Sections
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              children: [
                                // Settings & More List
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.05),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      if (_isAdmin)
                                        _buildMenuItem(
                                          icon: Icons.admin_panel_settings,
                                          title: 'Admin Console',
                                          subtitle: 'Manage app content',
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      const AdminDashboardScreen()),
                                            );
                                          },
                                          color: Colors.purple,
                                        ),
                                      _buildMenuItem(
                                        icon: Icons.logout,
                                        title: 'Logout',
                                        subtitle: 'Sign out from your account',
                                        onTap: _handleLogout,
                                        color: AppTheme.error,
                                        isDestructive: true,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // My Reviews Section
                                _buildSection(
                                  title: 'My Reviews',
                                  items: [
                                    _buildMenuItem(
                                      icon: Icons.create,
                                      title: 'Post a New Review',
                                      subtitle: 'Share your experience',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const PostReviewScreen()),
                                        );
                                      },
                                      color: AppTheme.primaryColor,
                                    ),
                                    const Divider(height: 1),
                                    _reviewsLoading
                                        ? const Center(
                                            child: CircularProgressIndicator())
                                        : _userReviews.isEmpty
                                            ? const Padding(
                                                padding: EdgeInsets.all(16),
                                                child: Text(
                                                    'No Reviews Posted Yet!',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        color: Colors.grey)),
                                              )
                                            : ListView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                itemCount: _userReviews.length,
                                                itemBuilder: (context, index) {
                                                  final rev =
                                                      _userReviews[index];
                                                  return ReviewCard(
                                                      review: rev);
                                                },
                                              )
                                  ],
                                ),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
