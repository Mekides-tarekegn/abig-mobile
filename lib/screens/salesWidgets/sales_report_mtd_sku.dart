import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/sales_report_model.dart';
import '../../providers/sales_providers.dart';
import 'sales_report_widgets.dart';

class MtdSkuReport extends ConsumerWidget {
  final SalesMtdParams params;
  final int selectedMonth;

  const MtdSkuReport({
    super.key,
    required this.params,
    required this.selectedMonth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = salesMtdSkuProvider(params);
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

  Widget _buildReport(SalesMtdSkuModel data) {
    final totalPcs = data.rows.fold<double>(
      0,
      (sum, row) => sum + row.totalPcs,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        SalesReportInfo(
          title: 'Monthly SKU Performance',
          subtitle: data.month ?? salesMonthNames[selectedMonth - 1],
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
                value: '${data.rows.length}',
                icon: Icons.category_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SalesSectionTitle('SKU sales quantities'),
        const SizedBox(height: 10),
        if (data.rows.isEmpty)
          const SalesEmptyState()
        else
          SalesSkuTable(rows: data.rows, averageLabel: 'Avg pcs/day'),
      ],
    );
  }
}
