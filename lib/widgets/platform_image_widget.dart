import 'package:flutter/material.dart';
import 'platform_image_io.dart'
    if (dart.library.html) 'platform_image_web.dart';

class PlatformImageWidget extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  const PlatformImageWidget({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return getPlatformImage(path, width, height, fit);
  }
}
