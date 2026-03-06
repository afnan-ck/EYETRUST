import 'package:flutter/material.dart';
import '../services/review_service.dart';
import '../models/comment_model.dart';
import '../services/auth_service.dart';
import 'dart:convert';
import '../widgets/expandable_text.dart';

class ReviewCommentsScreen extends StatefulWidget {
  final int reviewId;

  const ReviewCommentsScreen({Key? key, required this.reviewId})
      : super(key: key);

  @override
  _ReviewCommentsScreenState createState() => _ReviewCommentsScreenState();
}

class _ReviewCommentsScreenState extends State<ReviewCommentsScreen> {
  List<CommentModel> _comments = [];
  bool _isLoading = true;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    try {
      final comments =
          await ReviewService.fetchComments(widget.reviewId.toString());
      setState(() {
        _comments = comments;
        _isLoading = false;
      });
    } catch (e) {
      // Simple error handling – show a snackbar
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load comments: $e')),
      );
    }
  }

  // Decode JWT to extract user_id (int). Mirrors AuthService._decodeJWT.
  Future<int?> _getCurrentUserId() async {
    final token = await AuthService().getToken();
    if (token == null) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final Map<String, dynamic> data = jsonDecode(decoded);
      return data['user_id'] as int?;
    } catch (_) {
      return null;
    }
  }

  Future<void> _submitComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final userId = await _getCurrentUserId();
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }
    try {
      final response = await ReviewService.submitComment(
        reviewId: widget.reviewId.toString(),
        userId: userId.toString(),
        commentText: text,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Optimistically add comment to top of list
        setState(() {
          _comments.insert(
            0,
            CommentModel(
              id: 0, // placeholder, real id from backend could be parsed if needed
              userId: userId,
              text: text,
              createdAt: DateTime.now(),
              authorName: 'You',
            ),
          );
          _controller.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comment posted')),
        );
      } else {
        throw Exception('Server responded ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post comment: $e')),
      );
    }
  }

  Future<void> _showEditDialog(CommentModel comment) async {
    final editController = TextEditingController(text: comment.text);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Comment'),
        content: TextField(
          controller: editController,
          decoration: const InputDecoration(hintText: 'Enter new comment'),
          minLines: 1,
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (editController.text.trim().isNotEmpty) {
                Navigator.pop(context, editController.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result != comment.text) {
      try {
        final response = await ReviewService.editComment(
          commentId: comment.id.toString(),
          newText: result,
        );

        if (response.statusCode == 200) {
          setState(() {
            final index = _comments.indexWhere((c) => c.id == comment.id);
            if (index != -1) {
              _comments[index] = CommentModel(
                id: comment.id,
                userId: comment.userId,
                text: result,
                createdAt: comment
                    .createdAt, // Keep original timestamp or update if desired
              );
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Comment updated')),
          );
        } else {
          throw Exception('Failed to update comment');
        }
      } catch (e) {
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
        title: const Text('Comments'),
        backgroundColor: const Color(0xFF0A84FF), // Trust Blue theme
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _comments.isEmpty
                    ? const Center(child: Text('No comments yet'))
                    : ListView.builder(
                        reverse: false,
                        itemCount: _comments.length,
                        itemBuilder: (context, index) {
                          final comment = _comments[index];
                          return FutureBuilder<int?>(
                            future: _getCurrentUserId(),
                            builder: (context, snapshot) {
                              final currentUserId = snapshot.data;
                              final isOwner = currentUserId != null &&
                                  comment.userId == currentUserId;
                              return ListTile(
                                leading: comment.authorPhotoUrl != null
                                    ? CircleAvatar(
                                        backgroundImage: NetworkImage(
                                            comment.authorPhotoUrl!),
                                        radius: 16,
                                      )
                                    : const Icon(Icons.comment),
                                title: ExpandableText(
                                  text: comment.text,
                                  maxLines: 2,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                subtitle: Text(
                                  '${comment.authorName} • ${comment.createdAt.toLocal().toString().split('.').first}',
                                ),
                                trailing: isOwner
                                    ? _buildCommentActionMenu(context, comment)
                                    : null,
                              );
                            },
                          );
                        },
                      ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add a comment...',
                      border: OutlineInputBorder(),
                    ),
                    minLines: 1,
                    maxLines: 3,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFF0A84FF)),
                  onPressed: _submitComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentActionMenu(BuildContext context, CommentModel comment) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, size: 16, color: Colors.grey),
      onSelected: (value) {
        if (value == 'edit') {
          _showEditDialog(comment);
        } else if (value == 'delete') {
          _confirmDelete(context, comment.id.toString());
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, size: 20, color: Colors.blue),
              SizedBox(width: 8),
              Text('Edit'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, size: 20, color: Colors.red),
              SizedBox(width: 8),
              Text('Delete'),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, String commentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text('Are you sure you want to delete this comment?'),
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
        final response = await ReviewService.deleteComment(commentId);
        if (response.statusCode == 200) {
          _loadComments(); // Refresh list
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Comment deleted')),
          );
        } else {
          throw Exception('Failed to delete comment: ${response.statusCode}');
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }
}
