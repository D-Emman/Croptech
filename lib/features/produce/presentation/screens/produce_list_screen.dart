import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cropsec/app/theme/app_colors.dart';
import 'package:cropsec/app/theme/app_text_styles.dart';
import 'package:cropsec/core/widgets/cards.dart';
import 'package:cropsec/core/widgets/input_fields.dart';


import '../../widgets/produce_card.dart';
import '../../widgets/produce_filter.dart';

class ProduceListScreen extends StatefulWidget {
  const ProduceListScreen({super.key});

  @override
  _ProduceListScreenState createState() => _ProduceListScreenState();
}

class _ProduceListScreenState extends State<ProduceListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _sortBy = 'recent';
  bool _showFilters = false;

  final List<String> categories = [
    'All',
    'Vegetables',
    'Fruits',
    'Grains',
    'Dairy',
    'Poultry',
    'Livestock',
    'Fishery',
    'Spices',
  ];

  final List<String> sortOptions = [
    'Recent',
    'Price: Low to High',
    'Price: High to Low',
    'Distance',
    'Rating',
  ];

  final List<Map<String, dynamic>> featuredProduce = [
    {
      'id': '1',
      'name': 'Organic Tomatoes',
      'category': 'Vegetables',
      'price': '₹45/kg',
      'location': 'Bangalore, Karnataka',
      'rating': 4.8,
      'image': 'assets/images/tomatoes.jpg',
      'farmer': 'Patel Organic Farm',
      'isOrganic': true,
      'isFresh': true,
      'scamRisk': 'low',
    },
    {
      'id': '2',
      'name': 'Alphonso Mangoes',
      'category': 'Fruits',
      'price': '₹120/kg',
      'location': 'Ratnagiri, Maharashtra',
      'rating': 4.9,
      'image': 'assets/images/mangoes.jpg',
      'farmer': 'Ratnagiri Farms',
      'isOrganic': true,
      'isFresh': true,
      'scamRisk': 'low',
    },
    {
      'id': '3',
      'name': 'Basmati Rice',
      'category': 'Grains',
      'price': '₹85/kg',
      'location': 'Dehradun, Uttarakhand',
      'rating': 4.7,
      'image': 'assets/images/rice.jpg',
      'farmer': 'Dehradun Grains',
      'isOrganic': false,
      'isFresh': true,
      'scamRisk': 'medium',
    },
  ];

  final List<Map<String, dynamic>> produceList = [
    {
      'id': '4',
      'name': 'Fresh Carrots',
      'category': 'Vegetables',
      'price': '₹35/kg',
      'location': 'Pune, Maharashtra',
      'rating': 4.5,
      'image': 'assets/images/carrots.jpg',
      'farmer': 'Green Valley Farm',
      'isOrganic': true,
      'isFresh': true,
      'scamRisk': 'low',
    },
    {
      'id': '5',
      'name': 'Potatoes',
      'category': 'Vegetables',
      'price': '₹25/kg',
      'location': 'Agra, Uttar Pradesh',
      'rating': 4.3,
      'image': 'assets/images/potatoes.jpg',
      'farmer': 'Agra Farms',
      'isOrganic': false,
      'isFresh': true,
      'scamRisk': 'low',
    },
    {
      'id': '6',
      'name': 'Fresh Milk',
      'category': 'Dairy',
      'price': '₹60/liter',
      'location': 'Anand, Gujarat',
      'rating': 4.6,
      'image': 'assets/images/milk.jpg',
      'farmer': 'Amul Dairy',
      'isOrganic': true,
      'isFresh': true,
      'scamRisk': 'low',
    },
    {
      'id': '7',
      'name': 'Turmeric Powder',
      'category': 'Spices',
      'price': '₹180/kg',
      'location': 'Erode, Tamil Nadu',
      'rating': 4.4,
      'image': 'assets/images/turmeric.jpg',
      'farmer': 'Erode Spices',
      'isOrganic': true,
      'isFresh': true,
      'scamRisk': 'medium',
    },
    {
      'id': '8',
      'name': 'Bananas',
      'category': 'Fruits',
      'price': '₹40/dozen',
      'location': 'Kerala',
      'rating': 4.2,
      'image': 'assets/images/bananas.jpg',
      'farmer': 'Kerala Plantations',
      'isOrganic': false,
      'isFresh': true,
      'scamRisk': 'low',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Fresh Farm Produce',
                        style: AppTextStyles.heading3.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Direct from farmers to you',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.8),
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
                  // Search Bar
                  AppTextField(
                    controller: _searchController,
                    hintText: 'Search for produce, farmers, locations...',
                    prefixIcon: Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: () {
                        setState(() => _showFilters = !_showFilters);
                      },
                    ),
                    onChanged: (value) {
                      // Implement search
                    },
                  ),
                  const SizedBox(height: 16),
                  // Filters
                  if (_showFilters) ...[
                    ProduceFilter(
                      selectedCategory: _selectedCategory,
                      categories: categories,
                      onCategoryChanged: (category) {
                        setState(() => _selectedCategory = category);
                      },
                      sortBy: _sortBy,
                      sortOptions: sortOptions,
                      onSortChanged: (sort) {
                        setState(() => _sortBy = sort);
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Featured Produce Carousel
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Featured Produce',
                            style: AppTextStyles.heading4,
                          ),
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              'See All',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CarouselSlider(
                        options: CarouselOptions(
                          height: 220,
                          autoPlay: true,
                          enlargeCenterPage: true,
                          viewportFraction: 0.8,
                          autoPlayInterval: const Duration(seconds: 5),
                        ),
                        items:
                            featuredProduce.map((item) {
                              return ProduceCard(
                                produce: item,
                                isFeatured: true,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/produce-detail',
                                    arguments: item,
                                  );
                                }, showStatus: true,
                              );
                            }).toList(),
                      ),
                      const SizedBox(height: 32),
                      // All Produce
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('All Produce', style: AppTextStyles.heading4),
                          Chip(
                            label: Text(
                              '${produceList.length} items',
                              style: AppTextStyles.caption,
                            ),
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Produce Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = produceList[index];
                return ProduceCard(
                  produce: item,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/produce-detail',
                      arguments: item,
                    );
                  }, showStatus: true,
                );
              }, childCount: produceList.length),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/scam-detection');
        },
        icon: const Icon(Icons.security),
        label: const Text('Scan for Scams'),
        backgroundColor: AppColors.warning,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
