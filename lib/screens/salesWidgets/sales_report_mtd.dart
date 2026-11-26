import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/sales_report_model.dart';
import '../../providers/sales_providers.dart';
import 'sales_report_widgets.dart';

class MtdSalesReport extends ConsumerWidget {
  final SalesMtdParams params;
  final int selectedMonth;
  final int selectedYear;

  const MtdSalesReport({
    super.key,
    required this.params,
    required this.selectedMonth,
    required this.selectedYear,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = salesMtdProvider(params);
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

  Widget _buildReport(SalesMtdModel data) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        SalesReportInfo(
          title: 'Monthly Sales',
          subtitle:
              '${data.month ?? salesMonthNames[selectedMonth - 1]} $selectedYear',
          date: data.dataAsOf,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SalesStatCard(
                title: 'Days',
                value: '${data.days}',
                icon: Icons.calendar_month,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SalesStatCard(
                title: 'Days elapsed',
                value: '${data.daysElapsed}',
                icon: Icons.timelapse,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SalesSectionTitle('Daily sales quantities'),
        const SizedBox(height: 10),
        if (data.rows.isEmpty)
          const SalesEmptyState()
        else
          SalesDynamicTable(rows: data.rows),
      ],
    );
  }
}
