import 'package:affiliate_app/config/app_theme.dart';
import 'package:affiliate_app/services/affiliate_service.dart';
import 'package:flutter/foundation.dart';
import 'package:affiliate_app/widgets/custom_app_bar.dart';
import 'package:affiliate_app/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:affiliate_app/widgets/platform_image_widget.dart';

class CreateReviewScreen extends StatefulWidget {
  const CreateReviewScreen({Key? key}) : super(key: key);

  @override
  State<CreateReviewScreen> createState() => _CreateReviewScreenState();
}

class _CreateReviewScreenState extends State<CreateReviewScreen> {
  final _productNameController = TextEditingController();
  final _productLinkController = TextEditingController();
  final _reviewController = TextEditingController();
  final _affiliateService = AffiliateLinkConverter();

  List<XFile> _selectedImages = [];
  double _rating = 0;
  String? _selectedCategory;
  Map<String, dynamic>? _linkConversionResult;
  bool _isConverting = false;

  final List<String> _categories = [
    'Electronics',
    'Fashion',
    'Home & Kitchen',
    'Beauty',
    'Books',
    'Sports',
    'Toys',
    'Other',
  ];

  @override
  void dispose() {
    _productNameController.dispose();
    _productLinkController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
        if (_selectedImages.length > 5) {
          _selectedImages = _selectedImages.sublist(0, 5);
        }
      });
    }
  }

  Future<void> _convertLink() async {
    final url = _productLinkController.text.trim();
    if (url.isEmpty) {
      setState(() {
        _linkConversionResult = null;
      });
      return;
    }

    setState(() {
      _isConverting = true;
    });

    final result = await _affiliateService.validateAndConvert(
      url,
      false, // For demo, assuming non-affiliate user
    );

    setState(() {
      _linkConversionResult = result;
      _isConverting = false;
    });
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _postReview() {
    if (_productNameController.text.isEmpty || _reviewController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a rating')),
      );
      return;
    }

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Review posted successfully!'),
        backgroundColor: AppTheme.success,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const CustomAppBar(title: 'Create Review', showBackButton: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Name
            Text(
              'Product Name *',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _productNameController,
              hintText: 'Enter product name',
              prefixicon: Icons.shopping_bag,
              label: '',
            ),
            const SizedBox(height: 20),

            // Category Selection
            Text(
              'Category *',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  hint: const Text('Select category'),
                  isExpanded: true,
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Rating
            Text(
              'Your Rating *',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: AppTheme.warning,
                    size: 32,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = index + 1.0;
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 20),

            // Product Link with Auto-Conversion
            Text(
              'Product Link',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 4),
            const Text(
              'Paste any product URL from Amazon, Flipkart, Myntra, or Ajio',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _productLinkController,
              hintText: 'https://amazon.in/product/...',
              prefixicon: Icons.link,
              label: '',
              onChanged: (value) {
                // Debounce the conversion
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (_productLinkController.text == value) {
                    _convertLink();
                  }
                });
              },
            ),

            // Link Conversion Result
            if (_isConverting)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text('Detecting platform...'),
                  ],
                ),
              ),

            if (_linkConversionResult != null &&
                _linkConversionResult!['success'] == true)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppTheme.success.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: AppTheme.success, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Platform detected: ${_linkConversionResult!['platformInfo'].displayName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.success,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _linkConversionResult!['platformInfo'].logoAsset,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Product ID: ${_linkConversionResult!['productId']}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shopping_cart,
                              color: AppTheme.primaryColor, size: 16),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Shop Now button ready',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                          Text(
                            _linkConversionResult!['isUserAffiliateLink']
                                ? 'Your link'
                                : 'EyeTrust link',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            if (_linkConversionResult != null &&
                _linkConversionResult!['success'] == false)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppTheme.error, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _linkConversionResult!['error'],
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.error),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Photos
            Text(
              'Add Photos (Max 5)',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._selectedImages.asMap().entries.map((entry) {
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: PlatformImageWidget(
                          path: entry.value.path,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeImage(entry.key),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
                if (_selectedImages.length < 5)
                  GestureDetector(
                    onTap: _pickImages,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.grey.shade400,
                            style: BorderStyle.solid),
                      ),
                      child: const Icon(Icons.add_photo_alternate,
                          color: Colors.grey, size: 32),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Review Text
            Text(
              'Your Review *',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _reviewController,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Share your experience with this product...',
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Post Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _postReview,
                child: const Text('Post Review'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
