import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/sales_report_model.dart';
import '../../providers/sales_providers.dart';
import 'sales_report_widgets.dart';

// ============================================
// YTD SALES REPORT
// ============================================

class YtdSalesReport extends ConsumerWidget {
  final SalesYtdParams params;
  final int monthFrom;
  final int monthTo;

  const YtdSalesReport({
    super.key,
    required this.params,
    required this.monthFrom,
    required this.monthTo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = salesYtdProvider(params);
    final report = ref.watch(provider);

    return report.when(
      loading: () => const SalesLoadingState(),
      error: (error, stack) => SalesErrorState(
        error: error,
        onRetry: () => ref.invalidate(provider),
      ),
      data: (data) => SalesRefreshable(
        onRefresh: () async {
          ref.invalidate(provider);
          await ref.read(provider.future);
        },
        child: _buildReport(data),
      ),
    );
  }

  Widget _buildReport(SalesYtdModel data) {
    final totalPcs = data.rows.fold<double>(
      0,
      (sum, row) => sum + row.totalPcs,
    );

    final totalPacks = data.rows.fold<double>(
      0,
      (sum, row) => sum + row.totalPacks,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        SalesReportInfo(
          title: 'Yearly Sales',
          subtitle:
              '${data.year} (${salesMonthNames[monthFrom - 1]} - ${salesMonthNames[monthTo - 1]})',
          date: data.dataAsOf,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SalesStatCard(
                title: 'Total packs',
                value: formatSalesNumber(totalPacks),
                icon: Icons.inventory_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SalesStatCard(
                title: 'Total pieces',
                value: formatSalesNumber(totalPcs),
                icon: Icons.inventory_2_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SalesStatCard(
                title: 'Months',
                value: '${data.months}',
                icon: Icons.calendar_month,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SalesStatCard(
                title: 'Months elapsed',
                value: '${data.monthsElapsed}',
                icon: Icons.timelapse,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SalesSectionTitle('Monthly sales quantities'),
        const SizedBox(height: 10),
        if (data.rows.isEmpty)
          const SalesEmptyState()
        else
          SalesMonthlyTable(rows: data.rows),
      ],
    );
  }
}

// ============================================
// YTD BY SKU REPORT
// ============================================

class YtdSkuReport extends ConsumerWidget {
  final SalesYtdParams params;
  final int monthFrom;
  final int monthTo;

  const YtdSkuReport({
    super.key,
    required this.params,
    required this.monthFrom,
    required this.monthTo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = salesYtdSkuProvider(params);
    final report = ref.watch(provider);

    return report.when(
      loading: () => const SalesLoadingState(),
      error: (error, stack) => SalesErrorState(
        error: error,
        onRetry: () => ref.invalidate(provider),
      ),
      data: (data) => SalesRefreshable(
        onRefresh: () async {
          ref.invalidate(provider);
          await ref.read(provider.future);
        },
        child: _buildReport(data),
      ),
    );
  }

  Widget _buildReport(dynamic data) {
    final rows = data.rows as List<SalesSkuRow>;

    final totalPcs = rows.fold<double>(0, (sum, row) => sum + row.totalPcs);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        SalesReportInfo(
          title: 'Yearly SKU Performance',
          subtitle:
              '${data.year} (${salesMonthNames[monthFrom - 1]} - ${salesMonthNames[monthTo - 1]})',
          date: data.dataAsOf,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SalesStatCard(
                title: 'Total pieces',
                value: formatSalesNumber(totalPcs),
                icon: Icons.inventory_2_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SalesStatCard(
                title: 'Total SKUs',
                value: '${rows.length}',
                icon: Icons.category_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SalesSectionTitle('SKU sales quantities'),
        const SizedBox(height: 10),
        if (rows.isEmpty)
          const SalesEmptyState()
        else
          SalesSkuTable(rows: rows, averageLabel: 'Avg pcs/month'),
      ],
    );
  }
}
