import 'package:flutter/material.dart';
import '../theme.dart';

class StatusBadge extends StatelessWidget {
  final String status; // 'Paid', 'Partial', 'Pending'

  const StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;

    switch (status.toLowerCase()) {
      case 'paid':
        textColor = AppColors.paid;
        bgColor = AppColors.paidBg;
        break;
      case 'partial':
        textColor = AppColors.partial;
        bgColor = AppColors.partialBg;
        break;
      default: // Pending
        textColor = AppColors.pending;
        bgColor = AppColors.pendingBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}