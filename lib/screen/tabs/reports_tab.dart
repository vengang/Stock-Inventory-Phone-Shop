// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/report_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/core/utils/formatters.dart';
import 'package:phone_shop/model/stock_report_model.dart';
import 'package:phone_shop/model/stock_transaction_model.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/widget/empty_state_view.dart';
import 'package:phone_shop/widget/product_image.dart';

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final reportController = Get.find<ReportController>();

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Obx(() {
            final period = reportController.period.value;
            final date = reportController.selectedDate.value;
            final periodLabel = period == 'daily'
                ? AppFormatters.date(date)
                : period == 'monthly'
                    ? AppFormatters.monthYear(date)
                    : '${date.year}';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(
                      value: 'daily',
                      label: Text('Daily'),
                      icon: Icon(Icons.today_rounded, size: 18),
                    ),
                    ButtonSegment<String>(
                      value: 'monthly',
                      label: Text('Monthly'),
                      icon: Icon(Icons.calendar_view_month_rounded, size: 18),
                    ),
                    ButtonSegment<String>(
                      value: 'yearly',
                      label: Text('Yearly'),
                      icon: Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                  ],
                  selected: {period},
                  onSelectionChanged: (selection) =>
                      reportController.selectPeriod(selection.first),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous',
                        onPressed: reportController.previousPeriod,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () =>
                              _pickPeriod(context, reportController),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.date_range_rounded,
                                  size: 16,
                                  color: AppTheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  periodLabel,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next',
                        onPressed: reportController.nextPeriod,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
        const Divider(height: 1),
        Expanded(
          child: Obx(() {
            if (reportController.isLoading.value &&
                reportController.report.value == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (reportController.errorMessage.value != null &&
                reportController.report.value == null) {
              return EmptyStateView(
                icon: Icons.assessment_outlined,
                title: 'Unable to Load Report',
                subtitle: reportController.errorMessage.value!,
                actionLabel: 'Retry',
                onAction: reportController.fetchReport,
              );
            }

            final data = reportController.report.value;
            if (data == null) {
              return EmptyStateView(
                icon: Icons.assessment_outlined,
                title: 'No Report Data',
                subtitle: 'Pull to refresh or pick another period.',
                actionLabel: 'Refresh',
                onAction: reportController.fetchReport,
              );
            }

            return RefreshIndicator(
              onRefresh: reportController.fetchReport,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  if (reportController.isLoading.value)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  _SummaryGrid(summary: data.summary),
                  const SizedBox(height: 14),
                  _LowStockBanner(
                    lowStockCount: data.summary.lowStockCount,
                    outOfStockCount: data.summary.outOfStockCount,
                    onTap: () => Get.toNamed(AppRoutes.lowStockAlerts),
                  ),
                  const SizedBox(height: 18),
                  _BreakdownCard(
                    period: data.period,
                    breakdown: data.breakdown,
                  ),
                  const SizedBox(height: 18),
                  _TopProductsCard(products: data.topProducts),
                  const SizedBox(height: 18),
                  _RecentTransactionsCard(transactions: data.transactions),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _pickPeriod(
    BuildContext context,
    ReportController controller,
  ) async {
    final current = controller.selectedDate.value;
    final period = controller.period.value;

    if (period == 'yearly') {
      final pickedYear = await showDialog<int>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Select Year'),
          content: SizedBox(
            width: 300,
            height: 260,
            child: YearPicker(
              firstDate: DateTime(2020),
              lastDate: DateTime(DateTime.now().year + 5),
              selectedDate: current,
              onChanged: (value) => Navigator.of(dialogContext).pop(value.year),
            ),
          ),
        ),
      );
      if (pickedYear != null) {
        await controller.selectDate(DateTime(pickedYear, 1, 1));
      }
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 5, 12, 31),
      helpText: period == 'monthly' ? 'Pick any date in month' : 'Select date',
    );
    if (picked != null) {
      await controller.selectDate(
        period == 'monthly' ? DateTime(picked.year, picked.month, 1) : picked,
      );
    }
  }
}

class _SummaryGrid extends StatelessWidget {
  final StockReportSummary summary;

  const _SummaryGrid({required this.summary});

  @override
  Widget build(BuildContext context) {
    final netPrefix = summary.netQuantity > 0 ? '+' : '';
    final netColor = summary.netQuantity > 0
        ? AppTheme.success
        : summary.netQuantity < 0
            ? AppTheme.danger
            : AppTheme.textPrimary;

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.45,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _ReportKpiCard(
          label: 'Stock IN',
          value: '+${summary.totalInQuantity}',
          sublabel:
              '${summary.stockInCount} tx • ${AppFormatters.currency(summary.stockInValue)}',
          color: AppTheme.success,
          icon: Icons.arrow_downward_rounded,
        ),
        _ReportKpiCard(
          label: 'Stock OUT',
          value: '-${summary.totalOutQuantity}',
          sublabel:
              '${summary.stockOutCount} tx • ${AppFormatters.currency(summary.stockOutValue)}',
          color: AppTheme.danger,
          icon: Icons.arrow_upward_rounded,
        ),
        _ReportKpiCard(
          label: 'Net Change',
          value: '$netPrefix${summary.netQuantity}',
          sublabel: 'Units moved',
          color: netColor,
          icon: Icons.balance_rounded,
        ),
        _ReportKpiCard(
          label: 'Transactions',
          value: summary.totalTransactions.toString(),
          sublabel: 'Recorded in period',
          color: AppTheme.primary,
          icon: Icons.receipt_long_rounded,
        ),
      ],
    );
  }
}

class _ReportKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String sublabel;
  final Color color;
  final IconData icon;

  const _ReportKpiCard({
    required this.label,
    required this.value,
    required this.sublabel,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              sublabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LowStockBanner extends StatelessWidget {
  final int lowStockCount;
  final int outOfStockCount;
  final VoidCallback onTap;

  const _LowStockBanner({
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final totalAlerts = lowStockCount + outOfStockCount;
    final hasAlerts = totalAlerts > 0;
    final color = outOfStockCount > 0
        ? AppTheme.danger
        : hasAlerts
            ? AppTheme.warning
            : AppTheme.success;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      color: color.withValues(alpha: 0.06),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          hasAlerts ? Icons.warning_amber_rounded : Icons.check_circle_outline,
          color: color,
        ),
        title: Text(
          hasAlerts
              ? '$totalAlerts Low / Out-of-Stock Alert${totalAlerts == 1 ? '' : 's'}'
              : 'All products well stocked',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: color,
          ),
        ),
        subtitle: Text(
          hasAlerts
              ? '$outOfStockCount out of stock • $lowStockCount low stock'
              : 'Tap to inspect low-stock alerts',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final String period;
  final List<StockReportBreakdownItem> breakdown;

  const _BreakdownCard({
    required this.period,
    required this.breakdown,
  });

  @override
  Widget build(BuildContext context) {
    final title = period == 'yearly'
        ? 'Monthly Breakdown'
        : period == 'monthly'
            ? 'Daily Breakdown'
            : 'Hourly Breakdown';

    final maxQty = breakdown.fold<int>(1, (prev, item) {
      final larger = item.inQuantity > item.outQuantity
          ? item.inQuantity
          : item.outQuantity;
      return larger > prev ? larger : prev;
    });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Row(
                  children: [
                    _LegendDot(color: AppTheme.success, label: 'IN'),
                    SizedBox(width: 10),
                    _LegendDot(color: AppTheme.danger, label: 'OUT'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (breakdown.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'No stock movement recorded for this period.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              )
            else
              ...breakdown.map((item) {
                final inRatio = item.inQuantity / maxQty;
                final outRatio = item.outQuantity / maxQty;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 54,
                        child: Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (item.inQuantity > 0)
                              _BarLine(
                                ratio: inRatio,
                                color: AppTheme.success,
                                text: '+${item.inQuantity}',
                              ),
                            if (item.outQuantity > 0) ...[
                              if (item.inQuantity > 0)
                                const SizedBox(height: 3),
                              _BarLine(
                                ratio: outRatio,
                                color: AppTheme.danger,
                                text: '-${item.outQuantity}',
                              ),
                            ],
                            if (item.inQuantity == 0 && item.outQuantity == 0)
                              const Text(
                                '—',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${item.transactionsCount} tx',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _BarLine extends StatelessWidget {
  final double ratio;
  final Color color;
  final String text;

  const _BarLine({
    required this.ratio,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.05, 1.0),
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.12),
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 34,
          child: Text(
            text,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}

class _TopProductsCard extends StatelessWidget {
  final List<StockReportProductItem> products;

  const _TopProductsCard({required this.products});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Product Movement',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            if (products.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    'No product activity in this period.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              )
            else
              ...products.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      ProductImage(
                        imgUrl: item.imgUrl,
                        width: 42,
                        height: 42,
                        borderRadius: 10,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${item.sku} • Stock: ${item.currentQuantity}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '+${item.inQuantity} IN',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.success,
                            ),
                          ),
                          Text(
                            '-${item.outQuantity} OUT',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.danger,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  final List<StockTransactionModel> transactions;

  const _RecentTransactionsCard({required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Transactions in Period',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    'No transactions recorded in this period.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              )
            else
              ...transactions.take(15).map((tx) {
                final isIn = tx.isStockIn;
                final color = isIn ? AppTheme.success : AppTheme.danger;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: color.withValues(alpha: 0.12),
                    child: Icon(
                      isIn
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      color: color,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    tx.product?.name ?? 'Product #${tx.productId}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '${tx.creator?.name ?? 'Staff'} • ${AppFormatters.dateTime(tx.createdAt)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Text(
                    '${isIn ? '+' : '-'}${tx.quantity}',
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
