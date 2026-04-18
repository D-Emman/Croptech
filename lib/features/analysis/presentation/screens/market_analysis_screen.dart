import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cropsec/app/theme/app_colors.dart';
import 'package:cropsec/app/theme/app_text_styles.dart';
import 'package:cropsec/core/widgets/cards.dart';
import 'package:cropsec/features/analysis/presentation/widgets/price_chart.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class MarketAnalysisScreen extends StatefulWidget {
  const MarketAnalysisScreen({super.key});

  @override
  _MarketAnalysisScreenState createState() => _MarketAnalysisScreenState();
}

class _MarketAnalysisScreenState extends State<MarketAnalysisScreen> {
  String _selectedProduce = 'Tomatoes';
  String _selectedRegion = 'Bangalore';
  String _selectedPeriod = '1 Month';

  final List<String> produceItems = [
    'Tomatoes',
    'Potatoes',
    'Onions',
    'Carrots',
    'Mangoes',
    'Bananas',
    'Rice',
    'Wheat',
    'Milk',
  ];

  final List<String> regions = [
    'Bangalore',
    'Mumbai',
    'Delhi',
    'Chennai',
    'Kolkata',
    'Hyderabad',
  ];

  final List<String> periods = ['1 Week', '1 Month', '3 Months', '6 Months', '1 Year'];

  final List<Map<String, dynamic>> pricePredictions = [
    {
      'produce': 'Tomatoes',
      'currentPrice': 45,
      'predictedPrice': 52,
      'confidence': 85,
      'trend': 'up',
      'factors': ['Seasonal demand', 'Weather conditions'],
    },
    {
      'produce': 'Potatoes',
      'currentPrice': 25,
      'predictedPrice': 22,
      'confidence': 70,
      'trend': 'down',
      'factors': ['High supply', 'Import competition'],
    },
    {
      'produce': 'Onions',
      'currentPrice': 35,
      'predictedPrice': 40,
      'confidence': 78,
      'trend': 'up',
      'factors': ['Export demand', 'Storage costs'],
    },
    {
      'produce': 'Mangoes',
      'currentPrice': 120,
      'predictedPrice': 150,
      'confidence': 92,
      'trend': 'up',
      'factors': ['Seasonal peak', 'Export orders'],
    },
  ];

  final List<Map<String, dynamic>> marketTrends = [
    {'month': 'Jan', 'price': 40, 'demand': 'Medium'},
    {'month': 'Feb', 'price': 42, 'demand': 'High'},
    {'month': 'Mar', 'price': 45, 'demand': 'High'},
    {'month': 'Apr', 'price': 48, 'demand': 'Very High'},
    {'month': 'May', 'price': 52, 'demand': 'Very High'},
    {'month': 'Jun', 'price': 50, 'demand': 'High'},
  ];

  final List<Map<String, dynamic>> aiInsights = [
    {
      'title': 'Best Time to Sell',
      'description': 'Tomato prices peak in April-May',
      'icon': Icons.trending_up,
      'color': AppColors.success,
    },
    {
      'title': 'Regional Demand',
      'description': 'High demand in Bangalore and Mumbai',
      'icon': Icons.location_on,
      'color': AppColors.info,
    },
    {
      'title': 'Price Volatility',
      'description': 'Low volatility expected next month',
      'icon': Icons.analytics,
      'color': AppColors.warning,
    },
    {
      'title': 'Competition Alert',
      'description': 'New suppliers entering Bangalore market',
      'icon': Icons.warning,
      'color': AppColors.danger,
    },
  ];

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
                'Market Analysis',
                style: AppTextStyles.heading4.copyWith(
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2196F3), Color(0xFF21CBF3)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI-Powered Market Insights',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Real-time price predictions and trends',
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
                  // Filters
                  Row(
                    children: [
                      Expanded(
                        child: _buildFilterDropdown(
                          value: _selectedProduce,
                          items: produceItems,
                          hint: 'Select Produce',
                          onChanged: (value) {
                            setState(() => _selectedProduce = value!);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildFilterDropdown(
                          value: _selectedRegion,
                          items: regions,
                          hint: 'Select Region',
                          onChanged: (value) {
                            setState(() => _selectedRegion = value!);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildFilterDropdown(
                          value: _selectedPeriod,
                          items: periods,
                          hint: 'Select Period',
                          onChanged: (value) {
                            setState(() => _selectedPeriod = value!);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Price Chart
                  PriceChart(
                    title: 'Tomato Price Trend ($_selectedRegion)',
                    data: marketTrends,
                    period: _selectedPeriod,
                  ),
                  const SizedBox(height: 32),
                  // Price Predictions
                  Text(
                    'AI Price Predictions',
                    style: AppTextStyles.heading4,
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.2,
                    ),
                    itemCount: pricePredictions.length,
                    itemBuilder: (context, index) {
                      final prediction = pricePredictions[index];
                      return _buildPredictionCard(prediction);
                    },
                  ),
                  const SizedBox(height: 32),
                  // AI Insights
                  Text(
                    'AI Market Insights',
                    style: AppTextStyles.heading4,
                  ),
                  const SizedBox(height: 16),
                  ...aiInsights.map((insight) => _buildInsightCard(insight)),
                  const SizedBox(height: 24),
                  // Market Statistics
                  InfoCard(
                    title: 'Market Statistics',
                    subtitle: 'Current market conditions',
                    icon: Icons.bar_chart,
                    color: AppColors.primary,
                    children: [
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatItem(
                              'Avg Price',
                              '₹45/kg',
                              Icons.currency_rupee,
                              AppColors.primary,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              'Demand',
                              'High',
                              Icons.trending_up,
                              AppColors.success,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              'Supply',
                              'Medium',
                              Icons.inventory,
                              AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatItem(
                              'Volatility',
                              'Low',
                              Icons.show_chart,
                              AppColors.info,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              'Season',
                              'Peak',
                              Icons.calendar_today,
                              AppColors.secondary,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              'Competition',
                              'High',
                              Icons.people,
                              AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Recommendation
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.success),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: AppColors.success,
                          size: 32,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AI Recommendation',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.success,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Sell tomatoes now for maximum profit. Prices expected to stabilize next week.',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String value,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down),
          style: AppTextStyles.bodyMedium,
          onChanged: onChanged,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPredictionCard(Map<String, dynamic> prediction) {
    final isUp = prediction['trend'] == 'up';
    final percentage = ((prediction['predictedPrice'] - prediction['currentPrice']) /
        prediction['currentPrice'] *
        100)
        .round();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                prediction['produce'],
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isUp ? AppColors.success.withOpacity(0.1) : AppColors.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(
                      isUp ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 12,
                      color: isUp ? AppColors.success : AppColors.danger,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '$percentage%',
                      style: AppTextStyles.caption.copyWith(
                        color: isUp ? AppColors.success : AppColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '₹${prediction['currentPrice']}/kg',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Predicted',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '₹${prediction['predictedPrice']}/kg',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isUp ? AppColors.success : AppColors.danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: prediction['confidence'] / 100,
            backgroundColor: AppColors.background,
            color: prediction['confidence'] > 80
                ? AppColors.success
                : prediction['confidence'] > 60
                ? AppColors.warning
                : AppColors.danger,
            minHeight: 6,
          ),
          const SizedBox(height: 4),
          Text(
            '${prediction['confidence']}% confidence',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(Map<String, dynamic> insight) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: insight['color'].withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: insight['color'].withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: insight['color'].withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              insight['icon'],
              color: insight['color'],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight['title'],
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight['description'],
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}