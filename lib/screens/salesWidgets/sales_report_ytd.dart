import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/sales_report_model.dart';
import '../../providers/sales_providers.dart';
import 'sales_report_widgets.dart';
import 'sales_report_summary.dart';

// YTD SALES REPORT

class YtdSalesReport extends ConsumerWidget {
  final SalesYtdParams params;
  final int monthFrom;
  final int monthTo;
  final VoidCallback onDateError;

  const YtdSalesReport({
    super.key,
    required this.params,
    required this.monthFrom,
    required this.monthTo,
    required this.onDateError,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = salesYtdProvider(params);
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

  Widget _buildReport(SalesYtdModel data) {
    final totalPcs = data.rows.fold<double>(
      0.0,
      (sum, row) => sum + row.totalPcs,
    );

    final totalPacks = data.rows.fold<double>(
      0.0,
      (sum, row) => sum + row.totalPacks,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(2),
      children: [
        if (data.rows.isEmpty)
          const SalesEmptyState()
        else ...[
          SalesMonthlyTable(rows: data.rows),
          const SizedBox(height: 4),

          ReportSummary(
            items: [
              ReportSummaryItem(
                title: 'Total packs',
                value: formatSalesNumber(totalPacks),
              ),
              ReportSummaryItem(
                title: 'Total pieces',
                value: formatSalesNumber(totalPcs),
              ),
              ReportSummaryItem(title: 'Months', value: '${data.months}'),
              ReportSummaryItem(
                title: 'Months elapsed',
                value: '${data.monthsElapsed}',
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// YTD BY SKU REPORT

class YtdSkuReport extends ConsumerWidget {
  final SalesYtdParams params;
  final int monthFrom;
  final int monthTo;
  final VoidCallback onDateError;

  const YtdSkuReport({
    super.key,
    required this.params,
    required this.monthFrom,
    required this.monthTo,
    required this.onDateError,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = salesYtdSkuProvider(params);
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

  Widget _buildReport(dynamic data) {
    final rows = data.rows as List<SalesSkuRow>;

    final totalPcs = rows.fold<double>(0.0, (sum, row) => sum + row.totalPcs);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(2),
      children: [
        if (rows.isEmpty)
          const SalesEmptyState()
        else ...[
          SalesSkuTable(
            rows: rows,
            averageLabel: 'Avg pcs/month',
            dataAsOf: data.dataAsOf,
          ),
          const SizedBox(height: 4),

          ReportSummary(
            items: [
              ReportSummaryItem(
                title: 'Total pieces',
                value: formatSalesNumber(totalPcs),
              ),
              ReportSummaryItem(title: 'Total SKUs', value: '${rows.length}'),
            ],
          ),
        ],
      ],
    );
  }
}
