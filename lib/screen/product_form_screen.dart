// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/category_controller.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/model/product_model.dart';
import 'package:phone_shop/widget/product_image.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _skuController = TextEditingController();
  final _priceController = TextEditingController();
  final _imgUrlController = TextEditingController();
  final _descriptionController = TextEditingController();

  ProductModel? _editingProduct;
  int? _selectedCategoryId;

  bool get _isEditing => _editingProduct != null;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is ProductModel) {
      _editingProduct = arg;
      _selectedCategoryId = arg.categoryId;
      _nameController.text = arg.name;
      _brandController.text = arg.brand;
      _modelController.text = arg.model;
      _skuController.text = arg.sku;
      _priceController.text = arg.price.toStringAsFixed(2);
      _imgUrlController.text = arg.imgUrl ?? '';
      _descriptionController.text = arg.description ?? '';
    }

    final categoryController = Get.find<CategoryController>();
    if (categoryController.allCategories.isEmpty) {
      categoryController.fetchAllCategories();
    } else {
      _selectedCategoryId ??= categoryController.allCategories.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _imgUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) return;

    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    final productController = Get.find<ProductController>();

    final success = _isEditing
        ? await productController.updateProduct(
            id: _editingProduct!.id,
            categoryId: _selectedCategoryId!,
            name: _nameController.text,
            brand: _brandController.text,
            model: _modelController.text,
            sku: _skuController.text,
            price: price,
            imgUrl: _imgUrlController.text,
            description: _descriptionController.text,
          )
        : await productController.createProduct(
            categoryId: _selectedCategoryId!,
            name: _nameController.text,
            brand: _brandController.text,
            model: _modelController.text,
            sku: _skuController.text,
            price: price,
            imgUrl: _imgUrlController.text,
            description: _descriptionController.text,
          );

    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();
    final productController = Get.find<ProductController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Product' : 'New Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_isEditing)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.secondary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: AppTheme.secondary,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'New products start with 0 stock. Record a Stock IN transaction after creating.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Obx(() {
                    final categories = categoryController.allCategories;
                    if (_selectedCategoryId == null && categories.isNotEmpty) {
                      _selectedCategoryId = categories.first.id;
                    }
                    final hasSelected = categories
                        .any((cat) => cat.id == _selectedCategoryId);
                    final dropdownValue =
                        hasSelected ? _selectedCategoryId : null;

                    return DropdownButtonFormField<int>(
                      initialValue: dropdownValue,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: categories
                          .map(
                            (cat) => DropdownMenuItem<int>(
                              value: cat.id,
                              child: Text(cat.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedCategoryId = value);
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a category';
                        }
                        return null;
                      },
                    );
                  }),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Product Name',
                      hintText: 'e.g. iPhone 16 Pro',
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Product name is required';
                      if (text.length > 150) return 'Max 150 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _brandController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Brand',
                            hintText: 'Apple',
                          ),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return 'Brand is required';
                            if (text.length > 100) return 'Max 100 chars';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _modelController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Model',
                            hintText: 'A3293',
                          ),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return 'Model is required';
                            if (text.length > 100) return 'Max 100 chars';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _skuController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'SKU',
                            hintText: 'PH-APL-001',
                          ),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return 'SKU is required';
                            if (text.length > 50) return 'Max 50 chars';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Price (\$)',
                            hintText: '799.00',
                          ),
                          validator: (value) {
                            final parsed = double.tryParse(value?.trim() ?? '');
                            if (parsed == null) return 'Enter valid price';
                            if (parsed < 0) return 'Must be >= 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductImage(
                        imgUrl: _imgUrlController.text,
                        width: 56,
                        height: 56,
                        borderRadius: 12,
                        iconSize: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _imgUrlController,
                          keyboardType: TextInputType.url,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Image URL (Optional)',
                            hintText: 'https://example.com/phone.jpg',
                            prefixIcon: const Icon(Icons.image_outlined),
                            suffixIcon: _imgUrlController.text.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear image URL',
                                    onPressed: () {
                                      _imgUrlController.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  )
                                : null,
                          ),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return null;
                            if (text.length > 2048) {
                              return 'Max 2048 characters';
                            }
                            if (!ProductImage.isValidHttpUrl(text)) {
                              return 'Enter a valid http:// or https:// URL';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Obx(() {
                    final submitting = productController.isSubmitting.value;
                    return ElevatedButton(
                      onPressed: submitting ? null : _submit,
                      child: submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _isEditing ? 'Save Changes' : 'Create Product',
                            ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
