import 'dart:async';
import 'package:flutter/material.dart';
import '../services/search_service.dart';
import '../screens/profile_screen.dart';
import '../models/review_model.dart';
import '../widgets/review_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  bool _isLoading = false;
  List<dynamic> _users = [];
  List<ReviewModel> _reviews = [];
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final query = _controller.text.trim();
      if (query.length < 3) {
        setState(() {
          _users = [];
          _reviews = [];
          _error = null;
        });
        return;
      }
      setState(() {
        _isLoading = true;
        _error = null;
      });
      try {
        final result = await SearchService.search(query);
        setState(() {
          _users = result['users_results'] as List<dynamic>;

          // Convert review results to ReviewModel objects
          final reviewData = result['review_results'] as List<dynamic>;
          _reviews = reviewData.map((r) => ReviewModel.fromJson(r)).toList();

          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Input
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search products, reviews, or users...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) => _onSearchChanged(),
            ),
          ),

          // Loading Indicator
          if (_isLoading) const LinearProgressIndicator(),

          // Error Message
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),

          // No Results Message
          if (!_isLoading &&
              _users.isEmpty &&
              _reviews.isEmpty &&
              _controller.text.trim().length >= 3)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No results found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Try searching for product names, links, or users',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

          // Results List
          if (!_isLoading && (_users.isNotEmpty || _reviews.isNotEmpty))
            Expanded(
              child: ListView(
                children: [
                  // User Results Section
                  if (_users.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        children: [
                          const Icon(Icons.person, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Users (${_users.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ..._users.map((u) {
                      final int id = u['id'];
                      final String name = u['display_name'] ?? 'Unknown';
                      final double score =
                          (u['credibility_score'] ?? 0.0).toDouble();
                      final String? photoUrl = u['photo_url'];
                      final String? bio = u['bio'];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundImage: photoUrl != null
                                ? NetworkImage(photoUrl)
                                : null,
                            child: photoUrl == null
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          title: Text(name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (bio != null && bio.isNotEmpty)
                                Text(
                                  bio,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              Row(
                                children: [
                                  const Icon(Icons.verified,
                                      size: 14, color: Colors.blue),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Credibility: ${score.toStringAsFixed(1)}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => ProfileScreen(userId: id)));
                          },
                        ),
                      );
                    }),
                    const Divider(height: 32, thickness: 1),
                  ],

                  // Review Results Section
                  if (_reviews.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        children: [
                          const Icon(Icons.rate_review, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Reviews (${_reviews.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Display each review using ReviewCard widget
                    ..._reviews.map((review) {
                      return ReviewCard(
                        review: review,
                        onTap: () {
                          // Optional: navigate to review detail if needed
                          // For now, ReviewCard handles its own interactions
                        },
                      );
                    }),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
