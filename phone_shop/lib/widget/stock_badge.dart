// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:phone_shop/core/theme/app_theme.dart';

class StockBadge extends StatelessWidget {
  final int quantity;

  const StockBadge({super.key, required this.quantity});

  @override
  Widget build(BuildContext context) {
    late final Color color;
    late final String label;

    if (quantity <= 0) {
      color = AppTheme.danger;
      label = 'Out of stock';
    } else if (quantity <= 5) {
      color = AppTheme.warning;
      label = 'Low: $quantity';
    } else {
      color = AppTheme.success;
      label = '$quantity in stock';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
