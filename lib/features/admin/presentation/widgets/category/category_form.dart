import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:palmers/core/widgets/validation_error_widget.dart';
import 'package:palmers/core/extensions/context_extension.dart';

class CategoryForm extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic> categoryData, String? imagePath) onSubmit;
  final VoidCallback? onDeleteImage;
  final bool isLoading;

  final Map<String, List<String>>? validationErrors;
  final String? generalErrorMessage;
  final VoidCallback? onClearError;

  const CategoryForm({
    super.key,
    this.initialData,
    required this.onSubmit,
    this.onDeleteImage,
    this.isLoading = false,
    this.validationErrors,
    this.generalErrorMessage,
    this.onClearError,
  });

  @override
  State<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  File? _selectedImage;
  String? _currentImageUrl;
  bool _deleteExistingImage = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  @override
  void didUpdateWidget(CategoryForm oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.validationErrors != null && widget.validationErrors == null ||
        oldWidget.generalErrorMessage != null &&
            widget.generalErrorMessage == null) {}
  }

  void _initializeForm() {
    if (widget.initialData != null) {
      _nameController.text = widget.initialData!['name'] ?? '';
      _slugController.text = widget.initialData!['slug'] ?? '';
      _currentImageUrl = widget.initialData!['image_url'];
    }
    _nameController.addListener(_generateSlug);
    _nameController.addListener(_clearErrors);
    _slugController.addListener(_clearErrors);
  }

  void _clearErrors() {
    if (widget.onClearError != null &&
        (widget.validationErrors != null ||
            widget.generalErrorMessage != null)) {
      widget.onClearError!();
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

  Future<void> _pickImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        _deleteExistingImage = false;
      });
      _clearErrors();
    }
  }

  void _removeSelectedImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  void _deleteCurrentImage() {
    setState(() {
      _currentImageUrl = null;
      _deleteExistingImage = true;
    });
  }

  void _submit() {
    _clearErrors();

    if (!_formKey.currentState!.validate()) return;

    final categoryData = {
      'name': _nameController.text.trim(),
      'slug': _slugController.text.trim(),
    };
    String? imagePath;
    if (_selectedImage != null) {
      imagePath = _selectedImage!.path;
    }
    widget.onSubmit(categoryData, imagePath);
  }

  @override
  void dispose() {
    _nameController.removeListener(_generateSlug);
    _nameController.removeListener(_clearErrors);
    _slugController.removeListener(_clearErrors);
    _nameController.dispose();
    _slugController.dispose();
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
            if ((widget.validationErrors != null &&
                    widget.validationErrors!.isNotEmpty) ||
                (widget.generalErrorMessage != null &&
                    widget.generalErrorMessage!.isNotEmpty))
              ValidationErrorWidget(
                errors: widget.validationErrors ?? const {},
                generalMessage: widget.generalErrorMessage,
              ),

            _buildImageSection(),
            const SizedBox(height: 24),
            _buildFormFields(),
            const SizedBox(height: 32),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gambar Kategori',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (widget.validationErrors?.containsKey('image') == true)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.colorScheme.errorContainer.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: context.colorScheme.error.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  widget.validationErrors!['image']!.first,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.error,
                  ),
                ),
              ),

            if (_selectedImage != null) ...[
              _buildSelectedImagePreview(),
            ] else if (_currentImageUrl != null && !_deleteExistingImage) ...[
              _buildCurrentImagePreview(),
            ] else ...[
              _buildImagePicker(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedImagePreview() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(_selectedImage!, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Ganti Gambar'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _removeSelectedImage,
                icon: const Icon(Icons.delete),
                label: const Text('Hapus'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrentImagePreview() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              _currentImageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: theme.colorScheme.surface,
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image, size: 48),
                        Text('Gagal memuat gambar'),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Ganti Gambar'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _deleteCurrentImage();
                  if (widget.onDeleteImage != null) {
                    widget.onDeleteImage!();
                  }
                },
                icon: const Icon(Icons.delete),
                label: const Text('Hapus'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    final theme = Theme.of(context);
    return InkWell(
      onTap: _pickImage,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: theme.colorScheme.outline,
            style: BorderStyle.solid,
          ),
          color: theme.colorScheme.surface,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              'Pilih Gambar',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap untuk memilih gambar kategori',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Nama Kategori',
            hintText: 'Masukkan nama kategori',
            prefixIcon: const Icon(Icons.category),
            border: const OutlineInputBorder(),
            errorText: widget.validationErrors?['name']?.first,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _slugController,
          decoration: InputDecoration(
            labelText: 'Slug Kategori',
            hintText: 'slug-kategori-akan-dibuat-otomatis',
            prefixIcon: const Icon(Icons.link),
            border: const OutlineInputBorder(),
            errorText: widget.validationErrors?['slug']?.first,
          ),
        ),
      ],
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
                    ? 'Perbarui Kategori'
                    : 'Tambah Kategori',
              ),
      ),
    );
  }
}
