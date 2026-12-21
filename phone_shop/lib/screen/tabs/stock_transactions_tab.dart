// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/stock_transaction_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/core/utils/formatters.dart';
import 'package:phone_shop/model/stock_transaction_model.dart';
import 'package:phone_shop/widget/empty_state_view.dart';

class StockTransactionsTab extends StatelessWidget {
  const StockTransactionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final stockController = Get.find<StockTransactionController>();

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Obx(() {
            final current = stockController.filterType.value;
            return Row(
              children: [
                _FilterChipItem(
                  label: 'All',
                  selected: current == 'ALL',
                  onSelected: () => stockController.filterType.value = 'ALL',
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Stock IN',
                  selected: current == 'IN',
                  selectedColor: AppTheme.success,
                  onSelected: () => stockController.filterType.value = 'IN',
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Stock OUT',
                  selected: current == 'OUT',
                  selectedColor: AppTheme.danger,
                  onSelected: () => stockController.filterType.value = 'OUT',
                ),
              ],
            );
          }),
        ),
        const Divider(height: 1),
        Expanded(
          child: Obx(() {
            if (stockController.isLoading.value &&
                stockController.transactions.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (stockController.errorMessage.value != null &&
                stockController.transactions.isEmpty) {
              return EmptyStateView(
                icon: Icons.cloud_off_rounded,
                title: 'Unable to Load Stock History',
                subtitle: stockController.errorMessage.value!,
                actionLabel: 'Retry',
                onAction: () =>
                    stockController.fetchTransactions(refresh: true),
              );
            }

            final items = stockController.filteredTransactions;
            if (items.isEmpty) {
              return EmptyStateView(
                icon: Icons.swap_vert_circle_outlined,
                title: 'No Transactions Found',
                subtitle: 'Stock IN and OUT movements will appear here.',
                actionLabel: 'Refresh',
                onAction: () =>
                    stockController.fetchTransactions(refresh: true),
              );
            }

            return RefreshIndicator(
              onRefresh: () =>
                  stockController.fetchTransactions(refresh: true),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: items.length + (stockController.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == items.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: Obx(
                          () => stockController.isLoadingMore.value
                              ? const CircularProgressIndicator()
                              : OutlinedButton(
                                  onPressed:
                                      stockController.loadMoreTransactions,
                                  child: const Text('Load More History'),
                                ),
                        ),
                      ),
                    );
                  }

                  final tx = items[index];
                  final isIn = tx.isStockIn;
                  final color = isIn ? AppTheme.success : AppTheme.danger;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _showDetailSheet(
                        context,
                        stockController,
                        tx,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isIn
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_upward_rounded,
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.product?.name ??
                                        'Product #${tx.productId}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'By ${tx.creator?.name ?? 'User #${tx.createdBy}'} • ${AppFormatters.dateTime(tx.createdAt)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  if (tx.note != null &&
                                      tx.note!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      tx.note!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tx.type,
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${isIn ? '+' : '-'}${tx.quantity}',
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _showDetailSheet(
    BuildContext context,
    StockTransactionController controller,
    StockTransactionModel initialTx,
  ) async {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return FutureBuilder<StockTransactionModel?>(
          future: controller.getTransactionDetail(initialTx.id),
          initialData: initialTx,
          builder: (context, snapshot) {
            final tx = snapshot.data ?? initialTx;
            final isIn = tx.isStockIn;
            final color = isIn ? AppTheme.success : AppTheme.danger;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Transaction #${tx.id}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${tx.type} (${isIn ? '+' : '-'}${tx.quantity})',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      label: 'Product',
                      value: tx.product?.name ?? 'Product #${tx.productId}',
                    ),
                    if (tx.product != null)
                      _DetailRow(label: 'SKU', value: tx.product!.sku),
                    _DetailRow(
                      label: 'Recorded By',
                      value: tx.creator?.name ?? 'User #${tx.createdBy}',
                    ),
                    _DetailRow(
                      label: 'Date',
                      value: AppFormatters.dateTime(tx.createdAt),
                    ),
                    _DetailRow(
                      label: 'Note',
                      value: (tx.note != null && tx.note!.isNotEmpty)
                          ? tx.note!
                          : 'No note',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? selectedColor;
  final VoidCallback onSelected;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    this.selectedColor,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = selectedColor ?? AppTheme.primary;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: activeColor.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        color: selected ? activeColor : AppTheme.textSecondary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
