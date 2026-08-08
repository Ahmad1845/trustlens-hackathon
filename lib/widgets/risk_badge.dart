import 'package:flutter/material.dart';
import '../app_theme.dart';

class RiskBadge extends StatelessWidget {
  final String? riskLevel;

  const RiskBadge({Key? key, required this.riskLevel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String label = riskLevel ?? 'Pending';

    switch (riskLevel) {
      case 'Low':
        badgeColor = AppTheme.riskLow;
        break;
      case 'Medium':
        badgeColor = AppTheme.riskMedium;
        break;
      case 'High':
        badgeColor = AppTheme.riskHigh;
        break;
      default:
        badgeColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor, width: 1.5),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: badgeColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
