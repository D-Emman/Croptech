import 'package:flutter/material.dart';
import 'package:cropsec/app/theme/app_colors.dart';
import 'package:cropsec/app/theme/app_text_styles.dart';

class RiskIndicator extends StatelessWidget {
  final String riskLevel;
  final double? riskScore;
  final bool showLabel;
  final bool showScore;

  const RiskIndicator({
    super.key,
    required this.riskLevel,
    this.riskScore,
    this.showLabel = true,
    this.showScore = true,
  });

  Color _getRiskColor() {
    switch (riskLevel.toLowerCase()) {
      case 'critical':
        return AppColors.riskCritical;
      case 'high':
        return AppColors.riskHigh;
      case 'medium':
        return AppColors.riskMedium;
      case 'low':
        return AppColors.riskLow;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getRiskIcon() {
    switch (riskLevel.toLowerCase()) {
      case 'critical':
        return Icons.dangerous;
      case 'high':
        return Icons.warning;
      case 'medium':
        return Icons.error_outline;
      case 'low':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getRiskColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getRiskColor().withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getRiskIcon(),
            size: 16,
            color: _getRiskColor(),
          ),
          const SizedBox(width: 6),
          if (showLabel)
            Text(
              riskLevel.toUpperCase(),
              style: AppTextStyles.caption.copyWith(
                color: _getRiskColor(),
                fontWeight: FontWeight.w600,
              ),
            ),
          if (showScore && riskScore != null) ...[
            const SizedBox(width: 4),
            Text(
              '(${riskScore!.toStringAsFixed(0)}%)',
              style: AppTextStyles.caption.copyWith(
                color: _getRiskColor(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class RiskProgressBar extends StatelessWidget {
  final double riskScore;
  final double height;
  final bool showLabel;

  const RiskProgressBar({
    super.key,
    required this.riskScore,
    this.height = 8,
    this.showLabel = true,
  });

  Color _getRiskColor(double score) {
    if (score >= 80) return AppColors.riskCritical;
    if (score >= 60) return AppColors.riskHigh;
    if (score >= 40) return AppColors.riskMedium;
    return AppColors.riskLow;
  }

  String _getRiskLabel(double score) {
    if (score >= 80) return 'CRITICAL';
    if (score >= 60) return 'HIGH';
    if (score >= 40) return 'MEDIUM';
    return 'LOW';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Risk Level',
                style: AppTextStyles.caption,
              ),
              Text(
                '${riskScore.toStringAsFixed(0)}% (${_getRiskLabel(riskScore)})',
                style: AppTextStyles.caption.copyWith(
                  color: _getRiskColor(riskScore),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: height,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
            Container(
              height: height,
              width: riskScore * 2, // Assuming 0-100 score maps to 0-200 width
              decoration: BoxDecoration(
                color: _getRiskColor(riskScore),
                borderRadius: BorderRadius.circular(height / 2),
                gradient: LinearGradient(
                  colors: [
                    _getRiskColor(riskScore),
                    _getRiskColor(riskScore).withOpacity(0.7),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}