import 'package:flutter/material.dart';
import 'package:cropsec/app/routes.dart';
import 'package:cropsec/data/models/produce.dart';
import 'package:cropsec/core/services/produce_service.dart';
import 'package:cropsec/features/produce/widgets/produce_card.dart';

class BusinessDashboardScreen extends StatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  State<BusinessDashboardScreen> createState() => _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends State<BusinessDashboardScreen> {
  final ProduceService _produceService = ProduceService();
  List<Produce> _produces = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadProduces();
  }

  Future<void> _loadProduces() async {
    if (!mounted) return;

    setState(() => _isLoading = true);
    try {
      final produces = await _produceService.getMyProduces();
      if (mounted) {
        setState(() => _produces = produces);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load products: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Produce> get _filteredProduces {
    if (_selectedFilter == 'all') return _produces;
    return _produces
        .where((p) => p.status == _selectedFilter)
        .toList();
  }

  Widget _buildFilterChip(String label, String value) {
    return FilterChip(
      label: Text(label),
      selected: _selectedFilter == value,
      onSelected: (selected) {
        setState(() => _selectedFilter = value);
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Product',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.produceDetail,
                arguments: {'produceId': null},
              ).then((value) {
                if (value == true) {
                  _loadProduces();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadProduces,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('All', 'all'),
                  _buildFilterChip('Available', 'available'),
                  _buildFilterChip('Sold', 'sold'),
                  _buildFilterChip('Pending', 'pending'),
                  _buildFilterChip('Expired', 'expired'),
                ],
              ),
            ),
          ),

          // Stats Cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Listed',
                    _produces.length.toString(),
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Available',
                    _produces.where((p) => p.status == 'available').length.toString(),
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Sold',
                    _produces.where((p) => p.status == 'sold').length.toString(),
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'My Products',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Products List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredProduces.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No products listed yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to add your first product',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Product'),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.produceDetail,
                        arguments: {'produceId': null},
                      );
                    },
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: _loadProduces,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredProduces.length,
                itemBuilder: (context, index) {
                  final produce = _filteredProduces[index];
                  // return Padding(
                  //   padding: const EdgeInsets.only(bottom: 12),
                  //   child: ProduceCard(
                  //    produce: produce,
                  //     onTap: () {
                  //       Navigator.pushNamed(
                  //         context,
                  //         AppRoutes.produceDetail,
                  //         arguments: {
                  //           'produceId': produce.id,
                  //           'produceName': produce.name,
                  //         },
                  //       ).then((value) {
                  //         if (value == true) {
                  //           _loadProduces();
                  //         }
                  //       });
                  //     },
                  //     showStatus: true,
                  //   ),
                  // );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Dispose any controllers if you add them
    super.dispose();
  }
}