import 'package:flutter/material.dart';

Widget getPlatformImage(
    String path, double? width, double? height, BoxFit fit) {
  return Image.network(
    path,
    width: width,
    height: height,
    fit: fit,
  );
}
