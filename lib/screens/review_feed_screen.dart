import 'dart:async';
import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';
import '../services/notification_service.dart';
import '../widgets/review_card.dart';
import '../widgets/custom_app_bar.dart';
import 'search_screen.dart';
import 'notifications_screen.dart';
import 'PostReviewScreen.dart';
import 'review_detail_screen.dart';

class ReviewFeedScreen extends StatefulWidget {
  const ReviewFeedScreen({super.key});

  @override
  State<ReviewFeedScreen> createState() => _ReviewFeedScreenState();
}

class _ReviewFeedScreenState extends State<ReviewFeedScreen> {
  List<ReviewModel> _reviews = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _unreadCount = 0;
  Timer? _notificationTimer;

  @override
  void initState() {
    super.initState();
    _fetchReviews();
    _fetchNotifications();
    _notificationTimer = Timer.periodic(
        const Duration(seconds: 30), (_) => _fetchNotifications());
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchNotifications() async {
    try {
      final data = await NotificationService.fetchNotifications();
      if (mounted) {
        setState(() {
          _unreadCount = data['unread_count'] ?? 0;
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchReviews() async {
    // Step 1: Reset state and set loading
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Step 2: Fetch reviews from ReviewService
      final reviews = await ReviewService.fetchReviews();

      // Step 3: Update state with successful data
      setState(() {
        _reviews = reviews;
        _isLoading = false;
      });
    } catch (e) {
      // Step 4: Handle errors gracefully
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Community Reviews',
        showBackButton: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const NotificationsScreen()));
                  _fetchNotifications(); // Refresh count after return
                },
              ),
              if (_unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 14,
                      minHeight: 14,
                    ),
                    child: Text(
                      '$_unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading reviews',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _fetchReviews,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _reviews.isEmpty
                  ? const Center(child: Text('No reviews yet. Be the first!'))
                  : RefreshIndicator(
                      onRefresh: _fetchReviews,
                      child: ListView.builder(
                        itemCount: _reviews.length,
                        itemBuilder: (context, index) {
                          return ReviewCard(
                            review: _reviews[index],
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ReviewDetailScreen(
                                    review: _reviews[index],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PostReviewScreen()),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.create, color: Colors.white),
      ),
    );
  }
}
