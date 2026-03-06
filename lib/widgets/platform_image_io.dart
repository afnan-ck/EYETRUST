import 'dart:io';
import 'package:flutter/material.dart';

Widget getPlatformImage(
    String path, double? width, double? height, BoxFit fit) {
  // Check if it's a remote URL or local path
  if (path.startsWith('http') || path.startsWith('https')) {
    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
    );
  }
  return Image.file(
    File(path),
    width: width,
    height: height,
    fit: fit,
  );
}
