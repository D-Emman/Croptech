import 'package:flutter/material.dart';
import 'package:cropsec/app/theme/app_colors.dart';
import 'package:cropsec/app/theme/app_text_styles.dart';
import 'risk_indicator.dart';

class ScamAnalysisCard extends StatelessWidget {
  final Map<String, dynamic> analysis;
  final VoidCallback? onDetailsPressed;

  const ScamAnalysisCard({
    super.key,
    required this.analysis,
    this.onDetailsPressed,
  });

  Color _getRiskColor(String riskLevel) {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _getRiskColor(analysis['riskLevel']).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getRiskColor(analysis['riskLevel']).withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      analysis['isPotentialScam'] ? Icons.warning : Icons.check_circle,
                      color: _getRiskColor(analysis['riskLevel']),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      analysis['isPotentialScam'] ? 'Potential Scam Detected' : 'Content Appears Safe',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _getRiskColor(analysis['riskLevel']),
                      ),
                    ),
                  ],
                ),
                RiskIndicator(
                  riskLevel: analysis['riskLevel'],
                  riskScore: analysis['confidenceScore'],
                  showLabel: true,
                  showScore: true,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (analysis['scamType'] != null) ...[
              Text(
                'Scam Type: ${analysis['scamType']}',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              analysis['explanation'] ?? '',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (analysis['indicators'] != null && (analysis['indicators'] as List).isNotEmpty) ...[
              Text(
                'Red Flags:',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: (analysis['indicators'] as List).map<Widget>((indicator) {
                  return Chip(
                    label: Text(
                      indicator.toString(),
                      style: AppTextStyles.caption,
                    ),
                    backgroundColor: _getRiskColor(analysis['riskLevel']).withOpacity(0.1),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
            if (analysis['recommendations'] != null && (analysis['recommendations'] as List).isNotEmpty) ...[
              Text(
                'Recommendations:',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ...(analysis['recommendations'] as List).map<Widget>((recommendation) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 16,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          recommendation.toString(),
                          style: AppTextStyles.bodySmall,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
            if (onDetailsPressed != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onDetailsPressed,
                  child: const Text('View Detailed Analysis'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}