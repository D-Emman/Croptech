import 'package:flutter/material.dart';
import 'package:cropsec/app/theme/app_colors.dart';
import 'package:cropsec/app/theme/app_text_styles.dart';
import 'package:cropsec/core/widgets/cards.dart';
import 'package:cropsec/features/analysis/presentation/widgets/risk_indicator.dart';
import 'package:cropsec/features/analysis/presentation/widgets/scam_analysis_card.dart';
import 'package:fl_chart/fl_chart.dart';

class ScamDetectionScreen extends StatefulWidget {
  const ScamDetectionScreen({super.key});

  @override
  _ScamDetectionScreenState createState() => _ScamDetectionScreenState();
}

class _ScamDetectionScreenState extends State<ScamDetectionScreen> {
  final TextEditingController _analysisController = TextEditingController();
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;

  final List<Map<String, dynamic>> _scamAlerts = [
    {
      'id': '1',
      'title': 'Suspicious Listing Detected',
      'description': 'Price seems too low for organic produce',
      'riskLevel': 'high',
      'timestamp': '2 hours ago',
      'produce': 'Organic Tomatoes',
      'farmer': 'Unknown Seller',
    },
    {
      'id': '2',
      'title': 'Potential Payment Scam',
      'description': 'Seller asking for payment outside platform',
      'riskLevel': 'critical',
      'timestamp': '1 day ago',
      'produce': 'Premium Rice',
      'farmer': 'John Doe',
    },
    {
      'id': '3',
      'title': 'Fake Certification Claim',
      'description': 'Organic certification appears forged',
      'riskLevel': 'medium',
      'timestamp': '3 days ago',
      'produce': 'Fresh Vegetables',
      'farmer': 'Green Farms',
    },
  ];

  final List<Map<String, dynamic>> _scamStats = [
    {'month': 'Jan', 'scams': 12},
    {'month': 'Feb', 'scams': 8},
    {'month': 'Mar', 'scams': 15},
    {'month': 'Apr', 'scams': 10},
    {'month': 'May', 'scams': 7},
    {'month': 'Jun', 'scams': 5},
  ];

  Future<void> _analyzeContent() async {
    if (_analysisController.text.isEmpty) return;

    setState(() => _isAnalyzing = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _analysisResult = {
        'isPotentialScam': true,
        'confidenceScore': 85.5,
        'riskLevel': 'high',
        'indicators': [
          'Price significantly lower than market average',
          'Urgency pressure tactics',
          'Vague product description',
          'No farmer verification',
        ],
        'explanation':
        'This listing shows multiple red flags including suspicious pricing, lack of proper verification, and pressure tactics commonly used in agricultural scams.',
        'recommendations': [
          'Verify farmer credentials',
          'Check market price comparison',
          'Use platform payment only',
          'Request detailed product photos',
        ],
        'scamType': 'Price Manipulation',
      };
      _isAnalyzing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Scam Detection',
                style: AppTextStyles.heading4.copyWith(
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFB71C1C), Color(0xFFF44336)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI-Powered Fraud Detection',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Protecting farmers and businesses from scams',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Analysis
                  InfoCard(
                    title: 'Quick Content Analysis',
                    subtitle: 'Paste any text to check for scam indicators',
                    icon: Icons.security,
                    color: AppColors.warning,
                    children: [
                      const SizedBox(height: 16),
                      TextField(
                        controller: _analysisController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText:
                          'Paste listing description, chat message, or any content to analyze...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _isAnalyzing ? null : _analyzeContent,
                        icon: _isAnalyzing
                            ? const CircularProgressIndicator()
                            : const Icon(Icons.analytics),
                        label: Text(
                          _isAnalyzing ? 'Analyzing...' : 'Analyze Content',
                          style: AppTextStyles.buttonMedium,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.warning,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Analysis Result
                  if (_analysisResult != null) ...[
                    ScamAnalysisCard(
                      analysis: _analysisResult!,
                      onDetailsPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Detailed Analysis'),
                            content: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Scam Type: ${_analysisResult!['scamType']}',
                                    style:
                                    AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Detailed Explanation:',
                                    style:
                                    AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(_analysisResult!['explanation']),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Key Indicators:',
                                    style:
                                    AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  ..._analysisResult!['indicators']
                                      .map<Widget>((indicator) => Padding(
                                    padding: const EdgeInsets.only(
                                        top: 4),
                                    child: Text('• $indicator'),
                                  ))
                                      .toList(),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                  // Active Alerts
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Active Scam Alerts',
                        style: AppTextStyles.heading4,
                      ),
                      Chip(
                        label: Text(
                          '${_scamAlerts.length} alerts',
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        backgroundColor: AppColors.danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ..._scamAlerts.map((alert) => _buildAlertCard(alert)),
                  const SizedBox(height: 32),
                  // Statistics
                  Text(
                    'Monthly Scam Statistics',
                    style: AppTextStyles.heading4,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _scamStats
                                .asMap()
                                .entries
                                .map((entry) => FlSpot(
                              entry.key.toDouble(),
                              entry.value['scams'].toDouble(),
                            ))
                                .toList(),
                            isCurved: true,
                            color: AppColors.danger,
                            barWidth: 3,
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.danger.withOpacity(0.1),
                            ),
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Prevention Tips
                  InfoCard(
                    title: 'Scam Prevention Tips',
                    subtitle: 'How to stay safe on the platform',
                    icon: Icons.lightbulb_outline,
                    color: AppColors.info,
                    children: [
                      const SizedBox(height: 12),
                      _buildTip(
                        'Always verify farmer credentials',
                        Icons.verified_user,
                      ),
                      _buildTip(
                        'Use platform payment methods only',
                        Icons.payment,
                      ),
                      _buildTip(
                        'Check market price comparisons',
                        Icons.currency_exchange,
                      ),
                      _buildTip(
                        'Request detailed product photos',
                        Icons.photo_camera,
                      ),
                      _buildTip(
                        'Beware of urgency pressure tactics',
                        Icons.warning,
                      ),
                      _buildTip(
                        'Report suspicious activity immediately',
                        Icons.report,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getRiskColor(alert['riskLevel']).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getRiskColor(alert['riskLevel']).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getRiskColor(alert['riskLevel']).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.warning_amber,
              color: _getRiskColor(alert['riskLevel']),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      alert['title'],
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    RiskIndicator(
                      riskLevel: alert['riskLevel'],
                      showLabel: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  alert['description'],
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Chip(
                      label: Text(
                        alert['produce'],
                        style: AppTextStyles.caption,
                      ),
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(
                        alert['farmer'],
                        style: AppTextStyles.caption,
                      ),
                      backgroundColor: Colors.white,
                    ),
                    const Spacer(),
                    Text(
                      alert['timestamp'],
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.info,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Color _getRiskColor(String level) {
    switch (level) {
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
  void dispose() {
    _analysisController.dispose();
    super.dispose();
  }
}