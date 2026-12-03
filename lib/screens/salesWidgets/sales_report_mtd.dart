import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/sales_report_model.dart';
import '../../providers/sales_providers.dart';
import 'sales_report_widgets.dart';
import 'sales_report_summary.dart';

class MtdSalesReport extends ConsumerWidget {
  final SalesMtdParams params;
  final int selectedMonth;
  final int selectedYear;
  final VoidCallback onDateError;

  const MtdSalesReport({
    super.key,
    required this.params,
    required this.selectedMonth,
    required this.selectedYear,
    required this.onDateError,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = salesMtdProvider(params);
    final report = ref.watch(provider);

    return report.when(
      loading: () => const SalesLoadingState(),

      error: (error, stack) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            onDateError();
          }
        });

        return const SalesLoadingState();
      },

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
      padding: const EdgeInsets.all(2),
      children: [
        if (data.rows.isEmpty)
          const SalesEmptyState()
        else
          SalesDynamicTable(rows: data.rows),

        const SizedBox(height: 4),

        ReportSummary(
          items: [
            ReportSummaryItem(title: 'Days', value: '${data.days}'),
            ReportSummaryItem(
              title: 'Days elapsed',
              value: '${data.daysElapsed}',
            ),
          ],
        ),
      ],
    );
  }
}
