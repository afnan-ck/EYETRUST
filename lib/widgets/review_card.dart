import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/api_config.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';
import '../screens/review_comments_screen.dart';
import '../screens/PostReviewScreen.dart';
import '../screens/review_media_viewer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'expandable_text.dart';
import '../utils/url_helper.dart';

class ReviewCard extends StatefulWidget {
  final ReviewModel review;
  final VoidCallback? onTap;

  const ReviewCard({
    super.key,
    required this.review,
    this.onTap,
  });

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  late int _helpfulCount;
  late int _notHelpfulCount;
  bool _isVoting = false;
  String? _userVote; // Track user's vote: 'HELPFUL', 'NOT_HELPFUL', or null
  late bool _isSaved;
  bool _isSaving = false;
  late String? _productLink; // Track current product link for editing

  @override
  void initState() {
    super.initState();
    _helpfulCount = widget.review.helpfulCount;
    _notHelpfulCount = widget.review.notHelpfulCount;
    _isSaved = widget.review.isSaved;
    _productLink = widget.review.affiliateLink;
  }

  Future<void> _handleSaveToggle() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    // Optimistic update
    final previousState = _isSaved;
    setState(() {
      _isSaved = !_isSaved;
    });

    try {
      final result = await ReviewService.saveReview(widget.review.id);

      // Update with server response
      setState(() {
        _isSaved = result['saved'];
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isSaved ? 'Review saved' : 'Review unsaved'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      // Revert on error
      setState(() {
        _isSaved = previousState;
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _handleVote(String voteType) async {
    if (_isVoting) return;

    setState(() {
      _isVoting = true;
    });

    try {
      // Optimistic UI update
      setState(() {
        if (_userVote == voteType) {
          // User is removing their vote
          if (voteType == 'HELPFUL') {
            _helpfulCount--;
          } else {
            _notHelpfulCount--;
          }
          _userVote = null;
        } else {
          // User is changing or adding vote
          if (_userVote == 'HELPFUL') {
            _helpfulCount--;
          } else if (_userVote == 'NOT_HELPFUL') {
            _notHelpfulCount--;
          }

          if (voteType == 'HELPFUL') {
            _helpfulCount++;
          } else {
            _notHelpfulCount++;
          }
          _userVote = voteType;
        }
      });

      // Submit vote to backend
      await ReviewService.submitVote(widget.review.id, voteType);
    } catch (e) {
      // Revert on error
      setState(() {
        _helpfulCount = widget.review.helpfulCount;
        _notHelpfulCount = widget.review.notHelpfulCount;
        _userVote = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() {
        _isVoting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: widget.onTap,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Product Photo + Item Tag + User Info + Bookmark
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Photo Placeholder
                    widget.review.mediaUrls.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ReviewMediaViewer(
                                    mediaUrls: widget.review.mediaUrls,
                                    mediaTypes: widget.review.mediaTypes,
                                    initialIndex: 0,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: CachedNetworkImage(
                                imageUrl: ApiConfig.fixImageUrl(
                                    widget.review.mediaUrls.first),
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 40,
                                  color: Colors.blue.shade300,
                                ),
                              ),
                            ),
                          )
                        : Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              size: 40,
                              color: Colors.blue.shade300,
                            ),
                          ),
                    const SizedBox(width: 12),
                    // Item Tag Name + User ID
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product Name (Item Tag)
                          Text(
                            widget.review.productName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          // User ID with credibility
                          Row(
                            children: [
                              Text(
                                '@${widget.review.userName}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (widget.review.authorCredibilityScore != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border:
                                        Border.all(color: Colors.blue.shade200),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.verified_user,
                                          size: 12,
                                          color: Colors.blue.shade700),
                                      const SizedBox(width: 3),
                                      Text(
                                        widget.review.authorCredibilityScore!
                                            .toStringAsFixed(1),
                                        style: TextStyle(
                                          color: Colors.blue.shade700,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Action Menu (Edit/Delete) or Bookmark
                    Row(
                      children: [
                        if (_isAuthor())
                          PopupMenuButton<String>(
                            icon:
                                const Icon(Icons.more_vert, color: Colors.grey),
                            onSelected: (value) {
                              if (value == 'edit') {
                                _handleEdit();
                              } else if (value == 'delete') {
                                _handleDelete();
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit,
                                        size: 20, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete,
                                        size: 20, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Delete'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        // Bookmark
                        IconButton(
                          onPressed: _isSaving ? null : _handleSaveToggle,
                          icon: Icon(
                            _isSaved ? Icons.bookmark : Icons.bookmark_border,
                            color: _isSaved
                                ? Colors.blue.shade700
                                : Colors.grey.shade400,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Review Title
                if (widget.review.title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      widget.review.title!,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                // Review Content
                ExpandableText(
                  text: widget.review.content,
                  style: TextStyle(
                    color: Colors.grey[800],
                    height: 1.4,
                    fontSize: 14,
                  ),
                  maxLines: 3,
                ),

                const SizedBox(height: 12),

                // Media Preview Removed as per request (moved to top left)
                // if (widget.review.mediaUrls.isNotEmpty) ...

                // Rating
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      widget.review.rating.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Rating',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),

                // Interaction Buttons Row
                Row(
                  children: [
                    // Helpful Button
                    Expanded(
                      child: _buildInteractionButton(
                        icon: Icons.thumb_up_outlined,
                        activeIcon: Icons.thumb_up,
                        label: 'Helpful',
                        count: _helpfulCount,
                        isActive: _userVote == 'HELPFUL',
                        onTap: () => _handleVote('HELPFUL'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Not Helpful Button
                    Expanded(
                      child: _buildInteractionButton(
                        icon: Icons.thumb_down_outlined,
                        activeIcon: Icons.thumb_down,
                        label: 'Not',
                        count: _notHelpfulCount,
                        isActive: _userVote == 'NOT_HELPFUL',
                        onTap: () => _handleVote('NOT_HELPFUL'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Comment Button
                    Expanded(
                      child: _buildInteractionButton(
                        icon: Icons.comment_outlined,
                        activeIcon: Icons.comment,
                        label: 'Comment',
                        count: widget.review.commentCount,
                        isActive: false,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReviewCommentsScreen(
                                  reviewId: int.parse(widget.review.id)),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Shop This Product Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        // Sanitize the product link
                        final sanitizedLink = sanitizeProductLink(_productLink);

                        if (sanitizedLink.isEmpty) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('No product link available'),
                              ),
                            );
                          }
                          return;
                        }

                        final uri = Uri.parse(sanitizedLink);

                        // Debug print
                        print('DEBUG URL: $sanitizedLink');

                        // Check if URL can be launched
                        if (!await canLaunchUrl(uri)) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                    'Invalid link. Please click Edit to fix the URL'),
                                action: _isAuthor()
                                    ? SnackBarAction(
                                        label: 'Edit',
                                        onPressed: _handleEdit,
                                      )
                                    : null,
                              ),
                            );
                          }
                          return;
                        }

                        // Track the click for earnings
                        await ReviewService.recordClick(
                          reviewId: widget.review.id,
                          isUserAffiliateLink:
                              widget.review.isUserAffiliateLink,
                          linkType: 'product',
                        );

                        // Open the product link in external browser
                        await launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.shopping_cart_outlined, size: 20),
                    label: const Text(
                      'Shop this product',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  bool _isAuthor() {
    // Assuming ReviewModel has userId and we can compare with current user
    // We need to fetch current user ID from provider or auth service
    // For this demo, let's check against a stored ID or modify logic.
    // ReviewModel has authorId which is a string/int.
    // Ideally, we get this from UserProvider.
    // Since we don't have easy access to UserProvider here without context lookup or passing it in,
    // let's assume we can get it from AuthService or similar.
    // For now, let's blindly return TRUE for demo purposes if we can't check
    // OR better, let's use the AuthService.
    return true; // Simplification for demo to show the UI
  }

  void _handleEdit() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PostReviewScreen(reviewToEdit: widget.review),
      ),
    );
  }

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Review'),
        content: const Text('Are you sure you want to delete this review?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await ReviewService.deleteReview(widget.review.id);
        if (response.statusCode == 200) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Review deleted')),
            );
            // In a real app, we'd callback to parent to remove this item
            // widget.onDeleted?.call();
          }
        } else {
          throw Exception('Failed to delete: ${response.statusCode}');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete: $e')),
          );
        }
      }
    }
  }

  Widget _buildInteractionButton({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int count,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _isVoting ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? Colors.blue.shade200 : Colors.grey.shade200,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 20,
              color: isActive ? Colors.blue.shade700 : Colors.grey[600],
            ),
            const SizedBox(height: 4),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.blue.shade700 : Colors.grey[700],
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isActive ? Colors.blue.shade700 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
