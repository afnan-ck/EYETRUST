import 'package:affiliate_app/screens/saved_reviews_screen.dart';
import 'package:affiliate_app/screens/review_feed_screen.dart';
import 'package:affiliate_app/screens/profile_screen.dart';
import 'package:affiliate_app/screens/admin_dashboard_screen.dart'; // Admin Dashboard
import 'package:affiliate_app/theme/theme.dart';
import 'package:affiliate_app/providers/user_provider.dart'; // User Provider
import 'package:provider/provider.dart'; // Provider package
import 'package:flutter/material.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final bool isAdmin = userProvider.user.isAdmin;

    List<Widget> screens = [
      const ReviewFeedScreen(),
      const SavedReviewsScreen(),
      const ProfileScreen(),
    ];

    List<BottomNavigationBarItem> navItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'Home',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.bookmark_border),
        activeIcon: Icon(Icons.bookmark),
        label: 'Saved',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        activeIcon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];

    if (isAdmin) {
      screens.add(const AdminDashboardScreen());
      navItems.add(const BottomNavigationBarItem(
        icon: Icon(Icons.admin_panel_settings_outlined),
        activeIcon: Icon(Icons.admin_panel_settings),
        label: 'Admin',
      ));
    }

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.primaryColor.withValues(alpha: 0.5),
          iconSize: 28.0,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          items: navItems,
        ),
      ),
    );
  }
}
