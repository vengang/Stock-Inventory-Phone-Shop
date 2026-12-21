// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/stock_transaction_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/model/product_model.dart';

class StockTransactionFormScreen extends StatefulWidget {
  const StockTransactionFormScreen({super.key});

  @override
  State<StockTransactionFormScreen> createState() =>
      _StockTransactionFormScreenState();
}

class _StockTransactionFormScreenState
    extends State<StockTransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _noteController = TextEditingController();

  String _type = 'IN';
  int? _selectedProductId;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map) {
      if (args['type'] is String) {
        final rawType = (args['type'] as String).toUpperCase();
        if (rawType == 'IN' || rawType == 'OUT') {
          _type = rawType;
        }
      }
      if (args['product'] is ProductModel) {
        _selectedProductId = (args['product'] as ProductModel).id;
      }
    }

    final stockController = Get.find<StockTransactionController>();
    stockController.loadProductOptions();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _stepQuantity(int delta) {
    final current = int.tryParse(_quantityController.text.trim()) ?? 1;
    final next = (current + delta).clamp(1, 999999);
    setState(() {
      _quantityController.text = next.toString();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProductId == null) return;

    final quantity = int.parse(_quantityController.text.trim());
    final stockController = Get.find<StockTransactionController>();

    final success = await stockController.createTransaction(
      productId: _selectedProductId!,
      type: _type,
      quantity: quantity,
      note: _noteController.text,
    );

    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stockController = Get.find<StockTransactionController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Stock Movement'),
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
                  const Text(
                    'Transaction Type',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment<String>(
                        value: 'IN',
                        label: Text('Stock IN'),
                        icon: Icon(Icons.arrow_downward_rounded),
                      ),
                      ButtonSegment<String>(
                        value: 'OUT',
                        label: Text('Stock OUT'),
                        icon: Icon(Icons.arrow_upward_rounded),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _type = selection.first;
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  Obx(() {
                    final options = stockController.productOptions;
                    if (_selectedProductId == null && options.isNotEmpty) {
                      _selectedProductId = options.first.id;
                    }
                    final selectedProduct = options.firstWhereOrNull(
                      (p) => p.id == _selectedProductId,
                    );
                    final qty =
                        int.tryParse(_quantityController.text.trim()) ?? 0;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<int>(
                          initialValue: selectedProduct?.id,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Product',
                            prefixIcon: Icon(Icons.smartphone_outlined),
                          ),
                          items: options
                              .map(
                                (p) => DropdownMenuItem<int>(
                                  value: p.id,
                                  child: Text(
                                    '${p.name} (${p.sku}) — Stock: ${p.quantity}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => _selectedProductId = value);
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a product';
                            }
                            return null;
                          },
                        ),
                        if (selectedProduct != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Current Stock: ${selectedProduct.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'After: ${_type == 'IN' ? selectedProduct.quantity + qty : selectedProduct.quantity - qty}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: (_type == 'OUT' &&
                                            qty > selectedProduct.quantity)
                                        ? AppTheme.danger
                                        : AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton.outlined(
                        onPressed: () => _stepQuantity(-1),
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Quantity',
                          ),
                          validator: (value) {
                            final parsed =
                                int.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < 1) {
                              return 'Quantity must be at least 1';
                            }
                            if (_type == 'OUT') {
                              final selected = stockController.productOptions
                                  .firstWhereOrNull(
                                (p) => p.id == _selectedProductId,
                              );
                              if (selected != null &&
                                  parsed > selected.quantity) {
                                return 'Insufficient stock (available: ${selected.quantity})';
                              }
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        onPressed: () => _stepQuantity(1),
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _noteController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Note (Optional)',
                      hintText: 'e.g. Supplier delivery or customer sale',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value != null && value.length > 1000) {
                        return 'Max 1000 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  Obx(() {
                    final submitting = stockController.isSubmitting.value;
                    final isIn = _type == 'IN';
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isIn ? AppTheme.success : AppTheme.danger,
                      ),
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
                          : Text('Confirm Stock $_type'),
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
