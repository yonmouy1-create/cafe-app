import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../theme/app_theme.dart';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

String errorText(Object e) => e is ApiException ? e.message : 'Something went wrong.';

/// Network image with the café placeholder.
class CafeImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final double radius;

  const CafeImage({super.key, this.url, this.width, this.height, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: AppColors.surfaceContainer,
      child: const Icon(Icons.local_cafe, color: AppColors.outline),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: (url == null || url!.isEmpty)
          ? placeholder
          : Image.network(
              url!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
              loadingBuilder: (c, child, p) => p == null ? child : placeholder,
            ),
    );
  }
}

class RatingBadge extends StatelessWidget {
  final double rating;
  final int? count;
  const RatingBadge({super.key, required this.rating, this.count});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.star, size: 16, color: AppColors.star),
      const SizedBox(width: 2),
      Text(rating.toStringAsFixed(1), style: AppText.labelMd),
      if (count != null) ...[
        const SizedBox(width: 4),
        Text('($count)',
            style: AppText.labelMd.copyWith(color: AppColors.onSurfaceVariant)),
      ],
    ]);
  }
}

/// Full-width pill button in primary espresso brown.
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;

  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl)),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: AppColors.onPrimary))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(label,
                    style: AppText.titleMd.copyWith(color: AppColors.onPrimary)),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, size: 20),
                ],
              ]),
      ),
    );
  }
}

/// − 1 + control.
class QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  const QuantityStepper(
      {super.key, required this.value, this.onMinus, this.onPlus});

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, VoidCallback? f) => InkWell(
          onTap: f,
          customBorder: const CircleBorder(),
          child: SizedBox(
              width: 36, height: 36, child: Icon(i, size: 18, color: AppColors.onSurface)),
        );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        btn(Icons.remove, onMinus),
        SizedBox(
            width: 28,
            child: Center(child: Text('$value', style: AppText.titleMd))),
        btn(Icons.add, onPlus),
      ]),
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const SummaryRow(this.label, this.value, {super.key, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final s = bold ? AppText.titleLg : AppText.bodyMd;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: bold ? s : s.copyWith(color: AppColors.onSurfaceVariant)),
        Text(value, style: bold ? s : AppText.labelLg),
      ]),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final List<Widget> children;
  const SummaryCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(children: children),
    );
  }
}

class ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off, size: 40, color: AppColors.outline),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: AppText.bodyMd),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ]),
      ),
    );
  }
}