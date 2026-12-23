import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.imageUrl,
    required this.fallbackEmoji,
    required this.fallbackBg,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.emojiSize = 32,
  });

  final String? imageUrl;
  final String fallbackEmoji;
  final Color fallbackBg;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final double emojiSize;

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: fallbackBg,
      alignment: Alignment.center,
      child: Text(
        fallbackEmoji,
        style: TextStyle(fontSize: emojiSize),
      ),
    );
  }

  Widget _buildLoading() {
    return Container(
      width: width,
      height: height,
      color: fallbackBg,
      alignment: Alignment.center,
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.black.withValues(alpha: 0.25),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final source = imageUrl?.trim() ?? '';

    Widget child;

    if (source.isEmpty) {
      child = _buildFallback();
    } else if (source.startsWith('http://') || source.startsWith('https://')) {
      child = Image.network(
        source,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, img, progress) {
          if (progress == null) return img;
          return _buildLoading();
        },
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    } else if (source.startsWith('data:image/')) {
      try {
        final base64Part = source.split(',').last;
        final bytes = base64Decode(base64Part);
        child = Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _buildFallback(),
        );
      } catch (_) {
        child = _buildFallback();
      }
    } else if (!kIsWeb) {
      final file = File(source);
      if (file.existsSync()) {
        child = Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _buildFallback(),
        );
      } else {
        child = _buildFallback();
      }
    } else {
      child = _buildFallback();
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: child,
      ),
    );
  }
}
