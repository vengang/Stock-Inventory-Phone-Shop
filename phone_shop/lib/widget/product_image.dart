// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:phone_shop/core/theme/app_theme.dart';

class ProductImage extends StatelessWidget {
  final String? imgUrl;
  final double width;
  final double height;
  final double borderRadius;
  final double iconSize;
  final BoxFit fit;
  final Color? backgroundColor;

  const ProductImage({
    super.key,
    required this.imgUrl,
    this.width = 48,
    this.height = 48,
    this.borderRadius = 12,
    this.iconSize = 24,
    this.fit = BoxFit.cover,
    this.backgroundColor,
  });

  static bool isValidHttpUrl(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        Icons.phone_iphone_rounded,
        size: iconSize,
        color: AppTheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = imgUrl?.trim();
    if (!isValidHttpUrl(trimmed)) {
      return _buildPlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: backgroundColor ?? const Color(0xFFF1F5F9),
        child: Image.network(
          trimmed!,
          width: width,
          height: height,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: SizedBox(
                width: iconSize * 0.75,
                height: iconSize * 0.75,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (_, _, _) => _buildPlaceholder(),
        ),
      ),
    );
  }
}
