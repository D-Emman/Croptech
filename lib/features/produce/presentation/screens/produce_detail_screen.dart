import 'package:flutter/material.dart';
import 'package:cropsec/data/models/produce.dart';
import 'package:cropsec/core/services/produce_service.dart';
import 'package:cropsec/core/widgets/image_carousel.dart';
import 'package:cropsec/app/routes.dart';
import 'package:cropsec/core/constants/formatters.dart';
import 'package:cropsec/core/services/auth_service.dart';

import '../../../../core/constants/formatters.dart';

class ProduceDetailScreen extends StatefulWidget {
  final String? produceId;
  final String? produceName;

  const ProduceDetailScreen({
    super.key,
    this.produceId,
    this.produceName,
  });

  @override
  State<ProduceDetailScreen> createState() => _ProduceDetailScreenState();
}

class _ProduceDetailScreenState extends State<ProduceDetailScreen> {
  final ProduceService _produceService = ProduceService();
  final AuthService _authService = AuthService();
  Produce? _produce;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isOwner = false;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _qualityController = TextEditingController();
  final _categoryController = TextEditingController();
  final _locationController = TextEditingController();
  final _harvestDateController = TextEditingController();
  List<String> _images = [];

  @override
  void initState() {
    super.initState();
    if (widget.produceId != null) {
      _loadProduce();
    } else {
      _isEditing = true;
      _isLoading = false;
      _initializeNewProduce();
    }
  }

  void _initializeNewProduce() {
    // Set default values for new produce
    _unitController.text = 'kg';
    _qualityController.text = 'Grade A';
    _categoryController.text = 'Vegetables';
    _status = 'available';
  }

  Future<void> _loadProduce() async {
    if (!mounted) return;

    setState(() => _isLoading = true);
    try {
      final produce = await _produceService.getProduceById(widget.produceId!);
      if (mounted) {
        setState(() {
          _produce = produce;
          if (produce != null) {
            // Check if current user is owner
           // _isOwner = produce.sellerId == _authService.currentUserId;

            // Initialize controllers with existing data
            _nameController.text = produce.name;
            _descriptionController.text = produce.description;
            _priceController.text = produce.price.toString();
            _quantityController.text = produce.quantity.toString();
            _unitController.text = produce.unit;
            _qualityController.text = produce.quality;
            _categoryController.text = produce.category;
            _locationController.text = produce.location;
            _harvestDateController.text = produce.harvestDate;
            _images = List.from(produce.images);
            _status = produce.status;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load produce: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveProduce() async {
    // Validation
    if (_nameController.text.isEmpty) {
      _showError('Please enter produce name');
      return;
    }
    if (_priceController.text.isEmpty || double.tryParse(_priceController.text) == null) {
      _showError('Please enter a valid price');
      return;
    }
    if (_quantityController.text.isEmpty || double.tryParse(_quantityController.text) == null) {
      _showError('Please enter a valid quantity');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final produceData = {
        'name': _nameController.text,
        'description': _descriptionController.text,
        'price': double.parse(_priceController.text),
        'quantity': double.parse(_quantityController.text),
        'unit': _unitController.text,
        'quality': _qualityController.text,
        'category': _categoryController.text,
        'location': _locationController.text,
        'harvestDate': _harvestDateController.text,
        'status': _status,
        'images': _images,
      };

      if (widget.produceId == null) {
        // Create new produce
        await _produceService.createProduce(produceData);
        _showSuccess('Produce created successfully');
        Navigator.pop(context, true);
      } else {
        // Update existing produce
        await _produceService.updateProduce(widget.produceId!, produceData);
        _showSuccess('Produce updated successfully');
        setState(() => _isEditing = false);
        _loadProduce(); // Reload updated data
      }
    } catch (e) {
      _showError('Failed to save: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteProduce() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Produce'),
        content: const Text('Are you sure you want to delete this produce? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await _produceService.deleteProduce(widget.produceId!);
        _showSuccess('Produce deleted successfully');
        Navigator.pop(context, true);
      } catch (e) {
        _showError('Failed to delete: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _addImage() async {
    // TODO: Implement image picker
    // For now, add a placeholder
    setState(() {
      _images.add('https://via.placeholder.com/400x300?text=Produce+Image');
    });
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  String _status = 'available';

  Widget _buildViewMode() {
    if (_produce == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Produce not found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Carousel
          _images.isNotEmpty
              ? ImageCarousel(
            images: _images,
            onImageTap: (index) {
              // Show full screen image viewer
            },
          )
              : Container(
            height: 250,
            color: Colors.grey[100],
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_camera, size: 64, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('No images available'),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _produce!.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(_produce!.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _getStatusColor(_produce!.status).withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        _produce!.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _getStatusColor(_produce!.status),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Price and quantity
                Row(
                  children: [
                    Text(
                      Formatters.formatCurrency(_produce!.price),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const Text(
                      ' • ',
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      '${_produce!.quantity} ${_produce!.unit}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(),

                // Seller Info
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue[100],
                    child: Text(
                      _produce!.sellerName.isNotEmpty
                          ? _produce!.sellerName[0].toUpperCase()
                          : 'S',
                    ),
                  ),
                  title: Text(
                    _produce!.sellerName,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(_produce!.location),
                  trailing: !_isOwner
                      ? ElevatedButton.icon(
                    icon: const Icon(Icons.chat, size: 18),
                    label: const Text('Chat'),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.chat,
                        arguments: {
                          'otherUserId': _produce!.sellerId,
                          'otherUserName': _produce!.sellerName,
                        },
                      );
                    },
                  )
                      : null,
                ),

                const SizedBox(height: 16),
                const Divider(),

                // Description
                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _produce!.description,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 16),
                const Divider(),

                // Details
                const Text(
                  'Product Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                _buildDetailItem('Category', _produce!.category),
                _buildDetailItem('Quality', _produce!.quality),
                _buildDetailItem('Harvest Date', _produce!.harvestDate),
                _buildDetailItem('Location', _produce!.location),
                _buildDetailItem('Listed On', Formatters.formatDate(_produce!.createdAt)),

                const SizedBox(height: 24),

                // Action Buttons
                if (_isOwner)
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit'),
                              onPressed: () {
                                setState(() => _isEditing = true);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              label: const Text(
                                'Delete',
                                style: TextStyle(color: Colors.red),
                              ),
                              onPressed: _deleteProduce,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_produce!.status == 'available')
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              _showStatusChangeDialog();
                            },
                            child: const Text('Change Status'),
                          ),
                        ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.shopping_cart),
                      label: const Text('Make Offer'),
                      onPressed: () {
                        // Navigate to make offer screen
                      },
                    ),
                  ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditMode() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Images Section
          const Text(
            'Images',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),

          if (_images.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _images.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: NetworkImage(_images[index]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(4),
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.add_photo_alternate),
            label: const Text('Add Image'),
            onPressed: _addImage,
          ),

          const SizedBox(height: 24),

          // Form Fields
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Produce Name *',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.shopping_basket),
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.description),
            ),
            maxLines: 4,
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    labelText: 'Price *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Quantity *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.scale),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _unitController,
                  decoration: const InputDecoration(
                    labelText: 'Unit',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.straighten),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _qualityController,
                  decoration: const InputDecoration(
                    labelText: 'Quality',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.grade),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _categoryController,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category),
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Location',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_on),
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _harvestDateController,
            decoration: const InputDecoration(
              labelText: 'Harvest Date',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_today),
              hintText: 'YYYY-MM-DD',
            ),
          ),

          const SizedBox(height: 16),

          // Status Dropdown
          DropdownButtonFormField<String>(
            value: _status,
            decoration: const InputDecoration(
              labelText: 'Status',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.info),
            ),
            items: const [
              DropdownMenuItem(value: 'available', child: Text('Available')),
              DropdownMenuItem(value: 'sold', child: Text('Sold')),
              DropdownMenuItem(value: 'pending', child: Text('Pending')),
              DropdownMenuItem(value: 'expired', child: Text('Expired')),
            ],
            onChanged: (value) {
              setState(() => _status = value!);
            },
          ),

          const SizedBox(height: 32),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    if (widget.produceId == null) {
                      Navigator.pop(context);
                    } else {
                      setState(() => _isEditing = false);
                      _loadProduce(); // Reload original data
                    }
                  },
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProduce,
                  child: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                      : const Text('Save'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Not specified',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showStatusChangeDialog() async {
    final newStatus = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatusOption('available', 'Available', Colors.green),
            _buildStatusOption('sold', 'Sold', Colors.orange),
            _buildStatusOption('pending', 'Pending', Colors.blue),
            _buildStatusOption('expired', 'Expired', Colors.red),
          ],
        ),
      ),
    );

    if (newStatus != null && newStatus != _produce!.status) {
      setState(() => _isLoading = true);
      try {
        await _produceService.updateProduce(widget.produceId!, {
          'status': newStatus,
        });
        _showSuccess('Status updated successfully');
        _loadProduce();
      } catch (e) {
        _showError('Failed to update status: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildStatusOption(String value, String label, Color color) {
    return ListTile(
      leading: Icon(
        Icons.circle,
        color: color,
        size: 12,
      ),
      title: Text(label),
      trailing: _produce!.status == value
          ? const Icon(Icons.check, color: Colors.green)
          : null,
      onTap: () => Navigator.pop(context, value),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return Colors.green;
      case 'sold':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      case 'expired':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing
            ? widget.produceId == null
            ? 'Add New Produce'
            : 'Edit Produce'
            : widget.produceName ?? 'Produce Details'),
        actions: _isEditing
            ? null
            : [
          if (_isOwner)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() => _isEditing = true);
              },
            ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share functionality
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isEditing
          ? _buildEditMode()
          : _buildViewMode(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _qualityController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    _harvestDateController.dispose();
    super.dispose();
  }
}