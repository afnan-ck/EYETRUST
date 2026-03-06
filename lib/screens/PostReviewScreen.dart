import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:affiliate_app/config/app_theme.dart';
import 'package:affiliate_app/providers/user_provider.dart';
import 'package:affiliate_app/services/review_service.dart';
import 'package:affiliate_app/widgets/custom_app_bar.dart';
import '../models/review_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:affiliate_app/config/api_config.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:affiliate_app/widgets/platform_image_widget.dart';

class PostReviewScreen extends StatefulWidget {
  final ReviewModel? reviewToEdit;
  const PostReviewScreen({Key? key, this.reviewToEdit}) : super(key: key);

  @override
  State<PostReviewScreen> createState() => _PostReviewScreenState();
}

class _PostReviewScreenState extends State<PostReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _reviewController = TextEditingController();
  final _productNameController = TextEditingController();
  final _productLinkController = TextEditingController();

  double _rating = 0;
  bool _useOwnAffiliate = false;
  bool get _isEditing => widget.reviewToEdit != null;

  final ImagePicker _picker = ImagePicker();
  List<XFile> _mediaFiles = [];
  List<String> _existingMediaUrls = [];
  List<String> _removeMediaUrls = [];

  Future<void> _pickMedia() async {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Photos'),
              onTap: () async {
                Navigator.pop(context);
                final List<XFile> images = await _picker.pickMultiImage();
                if (images.isNotEmpty) {
                  setState(() => _mediaFiles.addAll(images));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Video'),
              onTap: () async {
                Navigator.pop(context);
                final XFile? video =
                    await _picker.pickVideo(source: ImageSource.gallery);
                if (video != null) {
                  setState(() => _mediaFiles.add(video));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _removeMedia(int index) {
    setState(() {
      _mediaFiles.removeAt(index);
    });
  }

  void _removeExistingMedia(String url) {
    setState(() {
      _existingMediaUrls.remove(url);
      _removeMediaUrls.add(url);
    });
  }

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final r = widget.reviewToEdit!;
      _titleController.text = r.title ?? '';
      _reviewController.text = r.content;
      _rating = r.rating;
      _productNameController.text = r.productName;
      _productLinkController.text = r.affiliateLink ?? '';
      _existingMediaUrls = List.from(r.mediaUrls);
    }
  }

  // Simple star rating widget (no external dependency)
  Widget _buildRatingBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        return IconButton(
          icon: Icon(
            starIndex <= _rating ? Icons.star : Icons.star_border,
            color: AppTheme.warning,
            size: 32,
          ),
          onPressed: () {
            setState(() {
              _rating = starIndex.toDouble();
            });
          },
        );
      }),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _reviewController.dispose();
    _productNameController.dispose();
    _productLinkController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    }

    final user = Provider.of<UserProvider>(context, listen: false).user;

    // Construct payload
    final Map<String, Object?> payload = {
      'title': _titleController.text.trim(),
      'text': _reviewController.text.trim(),
      'rating': _rating,
      'product_name': _productNameController.text.trim(),
      'product_link': _productLinkController.text.trim(),
    };

    if (!_isEditing) {
      // New review specific fields
      final affiliateTag = _useOwnAffiliate && user.isAffiliateAssociate
          ? user.affiliateTag
          : null;
      payload['affiliate_tag'] = affiliateTag;
      payload['user_id'] = user.uid;
    }

    try {
      final response = _isEditing
          ? await ReviewService.editReview(widget.reviewToEdit!.id, payload,
              mediaFiles: _mediaFiles, removeMediaUrls: _removeMediaUrls)
          : await ReviewService.submitReview(payload, mediaFiles: _mediaFiles);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(_isEditing
                  ? 'Review updated'
                  : 'Review submitted successfully')),
        );
        Navigator.of(context).pop(true); // Return true on success
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final showAffiliateOption = user.isAffiliateAssociate;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(
          title: _isEditing ? 'Edit Review' : 'Post Review',
          showBackButton: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text('Title *',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                maxLines: 1,
                decoration: InputDecoration(
                  hintText: 'Enter review title',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Title required' : null,
              ),
              const SizedBox(height: 20),

              // Rating
              const Text('Rating *',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildRatingBar(),
              const SizedBox(height: 20),

              // Product Name
              const Text('Product Name *',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _productNameController,
                decoration: InputDecoration(
                  hintText: 'Enter product name (e.g. iPhone 15 Pro)',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Product name required'
                    : null,
              ),
              const SizedBox(height: 20),

              // Product Link
              const Text('Product Link *',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _productLinkController,
                decoration: InputDecoration(
                  hintText: 'https://amazon.in/product/...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Link required';

                  final trimmed = value.trim().toLowerCase();
                  // Basic URL pattern
                  final pattern =
                      r'^(https?:\/\/)?([\w\-]+(\.[\w\-]+)+)([\w.,@?^=%&:/~+#-]*[\w@?^=%&/~+#-])?$';
                  final regExp = RegExp(pattern);
                  if (!regExp.hasMatch(trimmed)) return 'Enter a valid URL';

                  // Specific domain validation requested
                  // amazon.in, amzn.in, flipkart.com, meesho.com, myntra.com
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Affiliate option (conditional)
              if (showAffiliateOption && !_isEditing) ...[
                Row(
                  children: [
                    Switch(
                      activeColor: AppTheme.primaryColor,
                      value: _useOwnAffiliate,
                      onChanged: (val) =>
                          setState(() => _useOwnAffiliate = val),
                    ),
                    const Expanded(
                      child: Text(
                          'I am an Affiliate Associate: Use my own link',
                          style: TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              // Media Section
              const Text('Add Photos/Videos',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _pickMedia,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Attach Media'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              if (_existingMediaUrls.isNotEmpty || _mediaFiles.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      // Existing media
                      ..._existingMediaUrls.map((url) => Stack(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(right: 12),
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  border:
                                      Border.all(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: ApiConfig.fixImageUrl(url),
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const Center(
                                        child: CircularProgressIndicator()),
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.error),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 16,
                                child: GestureDetector(
                                  onTap: () => _removeExistingMedia(url),
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.red,
                                    child: Icon(Icons.close,
                                        size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          )),
                      // New media files
                      ..._mediaFiles.asMap().entries.map((entry) {
                        final index = entry.key;
                        final file = entry.value;
                        final isVideo =
                            file.name.toLowerCase().endsWith('.mp4') ||
                                file.name.toLowerCase().endsWith('.mov');

                        return Stack(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(right: 12),
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: isVideo
                                    ? Container(
                                        color: Colors.black87,
                                        child: const Center(
                                            child: Icon(Icons.videocam,
                                                color: Colors.white, size: 40)))
                                    : PlatformImageWidget(
                                        path: file.path,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 16,
                              child: GestureDetector(
                                onTap: () => _removeMedia(index),
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red,
                                  child: Icon(Icons.close,
                                      size: 14, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Review Text
              const Text('Review *',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reviewController,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: 'Share your experience with this product...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Review required' : null,
              ),
              const SizedBox(height: 32),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _submit,
                  child: Text(
                    _isEditing ? 'Save Changes' : 'Submit Review',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
