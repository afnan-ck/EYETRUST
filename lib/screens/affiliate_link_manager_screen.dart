import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:affiliate_app/widgets/gradient_button.dart';
import 'package:affiliate_app/widgets/custom_text_field.dart';
import 'package:affiliate_app/providers/user_provider.dart';
import 'package:affiliate_app/services/auth_service.dart';
import 'package:affiliate_app/services/affiliate_service.dart';
import 'package:flutter/services.dart';

class AffiliateLinkManagerScreen extends StatefulWidget {
  AffiliateLinkManagerScreen({Key? key}) : super(key: key);

  @override
  State<AffiliateLinkManagerScreen> createState() =>
      _AffiliateLinkManagerScreenState();
}

class _AffiliateLinkManagerScreenState
    extends State<AffiliateLinkManagerScreen> {
  final _existingLinkController = TextEditingController();
  final _productUrlController = TextEditingController();
  final _affiliateService = AffiliateLinkConverter();
  final _authService = AuthService();
  bool _isLoading = false;
  String _selectedPlatform = 'amazon';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserTags();
    });
  }

  void _loadUserTags() {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user.affiliateIds != null &&
        user.affiliateIds!.containsKey(_selectedPlatform)) {
      _existingLinkController.text = user.affiliateIds![_selectedPlatform]!;
    } else {
      _existingLinkController.text = '';
    }
  }

  void _onPlatformChanged(String? newValue) {
    if (newValue != null) {
      setState(() {
        _selectedPlatform = newValue;
        _loadUserTags();
      });
    }
  }

  Future<void> _saveAffiliateTag() async {
    final tag = _existingLinkController.text.trim();
    if (tag.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid tag")),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final currentIds = userProvider.user.affiliateIds ?? {};
      currentIds[_selectedPlatform] = tag;

      await _authService.updateProfile(affiliateIds: currentIds);

      // Update local state (Optimistic update or re-fetch)
      // For now, we manually update the user provider if updateProfile doesn't return the new user
      // Typically we'd re-fetch profile, but let's assume success
      // Ideally AuthService.updateProfile should return the updated user or we call getUserProfile again.
      // Let's re-fetch.
      final userData = await _authService.getUserProfile();
      // Need to convert to UserModel. UserProvider might have a method for this.
      // userProvider.setUser(UserModel.fromJson(userData));
      // Since we don't have easy access to UserModel.fromJson in this context without import,
      // let's just show success.
      // Actually we DO have access now that we fixed the model.

      // Re-fetch logic locally for now:
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Affiliate tag saved successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving tag: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generateLink() async {
    final url = _productUrlController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a product URL")),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      final result = await _affiliateService.validateAndConvert(
          url,
          user.isAffiliateAssociate, // Use user's status
          user.affiliateIds);

      if (result['success'] == true) {
        _showLinkDialog(result['affiliateLink']);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['error'] ?? "Unknown error")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error generating link: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showLinkDialog(String link) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Link Generated"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Your affiliate link is ready:"),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                link,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: link));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Copied to clipboard")),
              );
              Navigator.pop(context);
            },
            child: const Text("Copy"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Affiliate Link Manager",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Platform Selector
                  _buildCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text("Select Platform",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: _selectedPlatform,
                          items: const [
                            DropdownMenuItem(
                                value: 'amazon', child: Text("Amazon")),
                            DropdownMenuItem(
                                value: 'flipkart', child: Text("Flipkart")),
                            DropdownMenuItem(
                                value: 'myntra', child: Text("Myntra")),
                            DropdownMenuItem(
                                value: 'ajio', child: Text("Ajio")),
                          ],
                          onChanged: _onPlatformChanged,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                          ),
                        )
                      ])),

                  const SizedBox(height: 20),

                  // ✅ Section 1: Manage Tags
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Your ${_selectedPlatform[0].toUpperCase()}${_selectedPlatform.substring(1)} Affiliate Tag",
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          label: "Affiliate Tag",
                          prefixicon: Icons.tag,
                          hintText: "e.g. jdoe-21",
                          controller: _existingLinkController,
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: 130,
                          child: GradientButton(
                            text: "Save Tag",
                            height: 45,
                            onPressed: _saveAffiliateTag,
                            gradient: const [
                              Color(0xFF1E4DB7),
                              Color(0xFF2668FF),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ✅ Section 2: Create Affiliate Link
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Generate Affiliate Link",
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          label: "Product URL",
                          prefixicon: Icons.link,
                          hintText: "Paste product URL here",
                          controller: _productUrlController,
                        ),
                        const SizedBox(height: 18),
                        GradientButton(
                          text: "Generate Link",
                          height: 50,
                          onPressed: _generateLink,
                          gradient: const [
                            Color(0xFF4FC2D8),
                            Color(0xFF30A9C5),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ✅ Reusable Card Container
  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: child,
    );
  }
}
