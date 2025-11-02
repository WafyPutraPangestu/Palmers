import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/core/widgets/validation_error_widget.dart';
import 'package:palmers/features/category/domain/entities/category_entity.dart';
import 'package:palmers/features/category/presentation/bloc/category_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/category_event.dart';
import 'package:palmers/features/category/presentation/bloc/category_state.dart';

class ProductForm extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic> productData, List<String>? imagePaths)
  onSubmit;
  final bool isLoading;

  const ProductForm({
    super.key,
    this.initialData,
    required this.onSubmit,
    this.isLoading = false,
  });

  @override
  State<ProductForm> createState() => ProductFormState();
}

class ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountPriceController = TextEditingController();
  final _stockController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  List<File> _selectedImages = [];
  List<Map<String, dynamic>> _existingImages = [];
  CategoryEntity? _selectedCategory;
  bool _isActive = true;
  bool _deleteExistingImages = false;

  int? _initialCategoryId;

  Map<String, List<String>>? _validationErrors;
  String? _generalErrorMessage;

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _loadCategories();
  }

  void _initializeForm() {
    if (widget.initialData != null) {
      final data = widget.initialData!;
      _nameController.text = data['name'] ?? '';
      _slugController.text = data['slug'] ?? '';
      _descriptionController.text = data['description'] ?? '';
      _priceController.text = data['price']?.toString() ?? '';
      _discountPriceController.text = data['discount_price']?.toString() ?? '';
      _stockController.text = data['stock']?.toString() ?? '';
      _isActive = data['is_active'] ?? true;

      _initialCategoryId = data['category_id'];

      if (data['images'] != null) {
        _existingImages = List<Map<String, dynamic>>.from(data['images']);
      }
    }
    _nameController.addListener(_generateSlug);
  }

  void _loadCategories() {
    context.read<CategoryBloc>().add(const LoadCategoriesEvent(perPage: 50));
  }

  void _setCategoryFromInitialData(List<CategoryEntity> categories) {
    if (_initialCategoryId != null && _selectedCategory == null) {
      try {
        final matchingCategory = categories.firstWhere(
          (cat) => cat.id == _initialCategoryId,
        );

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _selectedCategory = matchingCategory;
            });
          }
        });
      } catch (e) {
        AppLogger.error('Category with ID $_initialCategoryId not found: $e');
      }
    }
  }

  String _generateSlugFromName(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }

  void _generateSlug() {
    final currentName = _nameController.text;
    final currentSlug = _slugController.text;
    if (currentSlug.isEmpty ||
        currentSlug == _generateSlugFromName(currentName)) {
      final newSlug = _generateSlugFromName(currentName);
      if (_slugController.text != newSlug) {
        _slugController.text = newSlug;
      }
    }
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _imagePicker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1024,
      maxHeight: 1024,
    );

    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((image) => File(image.path)));
      });
    }
  }

  void _removeSelectedImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _removeExistingImage(int index) {
    setState(() {
      _existingImages.removeAt(index);
    });
  }

  void handleValidationError(Map<String, List<String>>? errors) {
    setState(() {
      _validationErrors = errors;
    });
  }

  void handleGeneralError(String message) {
    setState(() {
      _generalErrorMessage = message;
    });
  }

  void _submit() {
    setState(() {
      _validationErrors = null;
      _generalErrorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      setState(() {
        _generalErrorMessage = 'Pilih kategori produk';
      });
      return;
    }

    if (widget.initialData == null && _selectedImages.isEmpty) {
      setState(() {
        _generalErrorMessage = 'Pilih minimal 1 gambar produk';
      });
      return;
    }

    final productData = {
      'name': _nameController.text.trim(),
      'slug': _slugController.text.trim(),
      'description': _descriptionController.text.trim(),
      'category_id': _selectedCategory!.id,
      'price': double.parse(_priceController.text),
      'discount_price': _discountPriceController.text.isNotEmpty
          ? double.parse(_discountPriceController.text)
          : null,
      'stock': int.parse(_stockController.text),
      'is_active': _isActive,
    };

    List<String>? imagePaths;
    if (_selectedImages.isNotEmpty) {
      imagePaths = _selectedImages.map((image) => image.path).toList();
    }

    widget.onSubmit(productData, imagePaths);
  }

  @override
  void dispose() {
    _nameController.removeListener(_generateSlug);
    _nameController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _discountPriceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if ((_validationErrors != null && _validationErrors!.isNotEmpty) ||
                _generalErrorMessage != null)
              ValidationErrorWidget(
                errors: _validationErrors ?? const {},
                generalMessage: _generalErrorMessage ?? '',
              ),

            _buildImageSection(),
            const SizedBox(height: 24),
            _buildBasicInfoSection(),
            const SizedBox(height: 24),
            _buildPricingSection(),
            const SizedBox(height: 24),
            _buildInventorySection(),
            const SizedBox(height: 32),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.image, color: context.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Gambar Produk',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            if (_validationErrors != null &&
                _validationErrors!.containsKey('images'))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _validationErrors!['images']!.first,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.error,
                  ),
                ),
              ),

            const SizedBox(height: 16),

            if (_existingImages.isNotEmpty) ...[
              Text('Gambar Saat Ini', style: context.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _existingImages.length,
                  itemBuilder: (context, index) {
                    final image = _existingImages[index];
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: context.colorScheme.outline,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                image['url'],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: context.colorScheme.surface,
                                    child: const Center(
                                      child: Icon(Icons.broken_image),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeExistingImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade600,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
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
              const SizedBox(height: 16),
            ],

            if (_selectedImages.isNotEmpty) ...[
              Text('Gambar Baru', style: context.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: context.colorScheme.outline,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _selectedImages[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeSelectedImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade600,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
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
              const SizedBox(height: 16),
            ],

            OutlinedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.add_photo_alternate),
              label: Text(
                _selectedImages.isEmpty && _existingImages.isEmpty
                    ? 'Pilih Gambar Produk'
                    : 'Tambah Gambar',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: context.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Informasi Dasar',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nama Produk',
                hintText: 'Masukkan nama produk',
                prefixIcon: const Icon(Icons.shopping_bag),
                border: const OutlineInputBorder(),
                errorText: _validationErrors?['name']?.first,
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _slugController,
              decoration: InputDecoration(
                labelText: 'Slug Produk',
                hintText: 'slug-produk-akan-dibuat-otomatis',
                prefixIcon: const Icon(Icons.link),
                border: const OutlineInputBorder(),
                errorText: _validationErrors?['slug']?.first,
              ),
            ),
            const SizedBox(height: 16),

            BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, state) {
                if (state is CategoryLoadedState) {
                  _setCategoryFromInitialData(state.categories);

                  final availableCategories = state.categories;
                  CategoryEntity? validSelectedCategory = _selectedCategory;

                  if (_selectedCategory != null) {
                    final exists = availableCategories.any(
                      (cat) => cat.id == _selectedCategory!.id,
                    );
                    if (!exists) {
                      validSelectedCategory = null;
                    }
                  }

                  return DropdownButtonFormField<CategoryEntity>(
                    value: validSelectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      prefixIcon: const Icon(Icons.category),
                      border: const OutlineInputBorder(),
                      errorText: _validationErrors?['category_id']?.first,
                    ),
                    isExpanded: true,
                    items: availableCategories.map((category) {
                      return DropdownMenuItem<CategoryEntity>(
                        value: category,
                        child: Text(
                          category.name,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      );
                    }).toList(),
                    onChanged: (category) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  );
                }
                return DropdownButtonFormField<CategoryEntity>(
                  decoration: const InputDecoration(
                    labelText: 'Memuat kategori...',
                    prefixIcon: Icon(Icons.category),
                    border: OutlineInputBorder(),
                  ),
                  isExpanded: true,
                  items: const [],
                  onChanged: null,
                );
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Deskripsi Produk',
                hintText: 'Masukkan deskripsi produk (opsional)',
                prefixIcon: const Icon(Icons.description),
                border: const OutlineInputBorder(),
                errorText: _validationErrors?['description']?.first,
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.attach_money, color: context.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Harga',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Harga Normal',
                hintText: '0',
                prefixIcon: const Icon(Icons.price_check),
                border: const OutlineInputBorder(),
                prefixText: 'Rp ',
                errorText: _validationErrors?['price']?.first,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Harga normal tidak boleh kosong';
                }
                if (double.tryParse(value) == null ||
                    double.parse(value) <= 0) {
                  return 'Harga harus berupa angka positif';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _discountPriceController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Harga Diskon (Opsional)',
                hintText: '0',
                prefixIcon: const Icon(Icons.local_offer),
                border: const OutlineInputBorder(),
                prefixText: 'Rp ',
                errorText: _validationErrors?['discount_price']?.first,
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final discountPrice = double.tryParse(value);
                  final normalPrice = double.tryParse(_priceController.text);

                  if (discountPrice == null || discountPrice <= 0) {
                    return 'Harga diskon harus berupa angka positif';
                  }
                  if (normalPrice != null && discountPrice >= normalPrice) {
                    return 'Harga diskon harus lebih kecil dari harga normal';
                  }
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventorySection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory, color: context.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Inventori & Status',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Stok',
                hintText: '0',
                prefixIcon: const Icon(Icons.inventory_2),
                border: const OutlineInputBorder(),
                errorText: _validationErrors?['stock']?.first,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Stok tidak boleh kosong';
                }
                if (int.tryParse(value) == null || int.parse(value) < 0) {
                  return 'Stok harus berupa angka non-negatif';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text('Status Aktif'),
              subtitle: Text(
                _isActive
                    ? 'Produk akan tampil di aplikasi'
                    : 'Produk tidak akan tampil di aplikasi',
              ),
              value: _isActive,
              onChanged: (value) {
                setState(() {
                  _isActive = value;
                });
              },
              secondary: Icon(
                _isActive ? Icons.visibility : Icons.visibility_off,
                color: context.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: widget.isLoading ? null : _submit,
        child: widget.isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
            : Text(
                widget.initialData != null
                    ? 'Perbarui Produk'
                    : 'Tambah Produk',
              ),
      ),
    );
  }
}
