import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppMedicineImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final Color? fallbackColor;
  final double iconSize;

  const AppMedicineImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.borderRadius = 12.0,
    this.fallbackColor,
    this.iconSize = 36.0,
  });

  @override
  Widget build(BuildContext context) {
    final cleanUrl = imageUrl.trim();
    final isNetworkUrl =
        cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://');

    final imageContent = isNetworkUrl
        ? CachedNetworkImage(
            imageUrl: cleanUrl,
            width: width,
            height: height,
            fit: fit,
            placeholder: (_, _) => Center(
              child: SizedBox(
                width: iconSize * 0.6,
                height: iconSize * 0.6,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ),
            errorWidget: (_, _, _) => _buildFallback(),
          )
        : _buildFallback();

    if (borderRadius > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: imageContent,
      );
    }

    return imageContent;
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: Colors.transparent,
      alignment: Alignment.center,
      child: Icon(
        Icons.medication_rounded,
        size: iconSize,
        color: fallbackColor ?? AppTheme.primaryGreen,
      ),
    );
  }
}