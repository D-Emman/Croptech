import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import 'package:cropsec/app/theme/app_colors.dart';
import 'package:cropsec/app/theme/app_text_styles.dart';
import 'package:cropsec/core/services/auth_service.dart';
import 'package:cropsec/core/widgets/cards.dart';
import 'package:cropsec/features/dashboard/presentation/widgets/stats_card.dart';
import 'package:cropsec/features/dashboard/presentation/widgets/quick_actions.dart';

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key});

  @override
  _FarmerDashboardState createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  int _notificationCount = 3;
  int _unreadMessages = 2;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().user;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back,',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.fullName ?? 'Farmer',
                                style: AppTextStyles.heading3.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          badges.Badge(
                            position: badges.BadgePosition.topEnd(top: -5, end: -5),
                            badgeContent: Text(
                              _notificationCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                            child: IconButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/notifications');
                              },
                              icon: const Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user?.farmName ?? 'Your Farm',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: Colors.white.withOpacity(0.9),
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
                children: [
                  // Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: 'Active Listings',
                          value: '12',
                          icon: Icons.storefront_outlined,
                          color: AppColors.primary,
                          onTap: () {
                            Navigator.pushNamed(context, '/my-listings');
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StatsCard(
                          title: 'Pending Orders',
                          value: '5',
                          icon: Icons.shopping_cart_outlined,
                          color: AppColors.secondary,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/orders',
                              arguments: {'filter': 'pending'},
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: 'Total Revenue',
                          value: '₦24,500',
                          icon: Icons.currency_rupee_outlined,
                          color: AppColors.success,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StatsCard(
                          title: 'Trust Score',
                          value: '92/100',
                          icon: Icons.verified_outlined,
                          color: AppColors.info,
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Quick Actions
                  QuickActions(
                    actions: [
                      QuickActionItem(
                        icon: Icons.add_circle_outline,
                        label: 'Add Produce',
                        color: AppColors.primary,
                        onTap: () {
                          Navigator.pushNamed(context, '/add-produce');
                        },
                      ),
                      QuickActionItem(
                        icon: Icons.analytics_outlined,
                        label: 'Market Analysis',
                        color: AppColors.info,
                        onTap: () {
                          Navigator.pushNamed(context, '/market-analysis');
                        },
                      ),
                      QuickActionItem(
                        icon: Icons.chat_outlined,
                        label: 'Messages',
                        badgeCount: _unreadMessages,
                        color: AppColors.secondary,
                        onTap: () {
                          Navigator.pushNamed(context, '/chat-list');
                        },
                      ),
                      QuickActionItem(
                        icon: Icons.security_outlined,
                        label: 'Scam Detection',
                        color: AppColors.warning,
                        onTap: () {
                          Navigator.pushNamed(context, '/scam-detection');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Recent Orders
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Orders',
                        style: AppTextStyles.heading4,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/orders');
                        },
                        child: Text(
                          'View All',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(3, (index) => _buildOrderCard(index)),
                  const SizedBox(height: 32),
                  // Price Alerts
                  InfoCard(
                    title: 'Price Alert',
                    subtitle: 'Tomato prices expected to rise by 15% this week',
                    icon: Icons.trending_up,
                    color: AppColors.success,
                    onTap: () {
                      Navigator.pushNamed(context, '/price-forecast');
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add-produce');
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildOrderCard(int index) {
    final orders = [
      {
        'id': '#ORD1001',
        'business': 'Big Bazaar',
        'produce': 'Organic Tomatoes',
        'quantity': '50 kg',
        'amount': '₦2,500',
        'status': 'Processing',
        'statusColor': AppColors.secondary,
      },
      {
        'id': '#ORD1002',
        'business': 'Green Restaurant',
        'produce': 'Fresh Carrots',
        'quantity': '30 kg',
        'amount': '₦1,200',
        'status': 'Confirmed',
        'statusColor': AppColors.info,
      },
      {
        'id': '#ORD1003',
        'business': 'Jain Exports',
        'produce': 'Premium Rice',
        'quantity': '100 kg',
        'amount': '₦5,000',
        'status': 'Delivered',
        'statusColor': AppColors.success,
      },
    ];

    final order = orders[index % orders.length];
    var id = order['id']!.toString();
    var status = order['status']!.toString();
    // var ordcolor = order['statusColor']!.toColor();
    var ordcolor = AppColors.secondary;
    var amount = order['amount']!.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  id,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${order['produce']!} • ${order['business']!}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ordcolor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        status,
                        style: AppTextStyles.caption.copyWith(
                          color: ordcolor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      amount,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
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
}