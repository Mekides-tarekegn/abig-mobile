import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/sales_report_model.dart';
import '../../providers/sales_providers.dart';
import 'sales_report_widgets.dart';
import 'sales_report_summary.dart';

class MtdSkuReport extends ConsumerWidget {
  final SalesMtdParams params;
  final int selectedMonth;
  final VoidCallback onDateError;

  const MtdSkuReport({
    super.key,
    required this.params,
    required this.selectedMonth,
    required this.onDateError,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = salesMtdSkuProvider(params);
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

  Widget _buildReport(SalesMtdSkuModel data) {
    final totalPcs = data.rows.fold<double>(
      0.0,
      (sum, row) => sum + row.totalPcs,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(2),
      children: [
        if (data.rows.isEmpty)
          const SalesEmptyState()
        else ...[
          SalesSkuTable(
            rows: data.rows,
            averageLabel: 'Avg pcs/day',
            dataAsOf: data.dataAsOf,
          ),

          ReportSummary(
            items: [
              ReportSummaryItem(
                title: 'Total pieces',
                value: formatSalesNumber(totalPcs),
              ),
              ReportSummaryItem(
                title: 'Total SKUs',
                value: '${data.rows.length}',
              ),
            ],
          ),
        ],
      ],
    );
  }
}
