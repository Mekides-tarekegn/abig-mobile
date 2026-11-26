import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/production_report_providers.dart';

import 'production_report_summary.dart';
import 'production_report_table.dart';

class ProductionReportTabContent extends ConsumerWidget {
  final int tabIndex;
  final int year;
  final int month;
  final int monthFrom;
  final int monthTo;

  const ProductionReportTabContent({
    super.key,
    required this.tabIndex,
    required this.year,
    required this.month,
    required this.monthFrom,
    required this.monthTo,
  });

  // =========================================
  // MAIN REPORT SWITCH
  // =========================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (tabIndex) {
      case 0:
        return _mtdReport(ref);

      case 1:
        return _mtdSkuReport(ref);

      case 2:
        return _ytdReport(ref);

      case 3:
        return _ytdSkuReport(ref);

      default:
        return const Center(child: Text('Invalid report'));
    }
  }

  // =========================================
  // 1. MTD DAILY REPORT
  // =========================================

  Widget _mtdReport(WidgetRef ref) {
    final filter = MtdReportFilter(year: year, month: month);

    final provider = productionMtdProvider(filter);

    return ref
        .watch(provider)
        .when(
          loading: _loading,
          error: (error, stack) =>
              _error(error, () => ref.invalidate(provider)),
          data: (report) {
            final totalPacks = report.rows.fold<int>(
              0,
              (sum, row) => sum + row.totalPacks,
            );

            final totalPcs = report.rows.fold<int>(
              0,
              (sum, row) => sum + row.totalPcs,
            );

            return _reportContent(
              company: report.company,
              series: report.series,
              dataAsOf: report.dataAsOf,
              summary: [
                ReportSummaryItem(
                  title: 'Total Packs',
                  value: _number(totalPacks),
                  icon: Icons.inventory_2_outlined,
                ),
                ReportSummaryItem(
                  title: 'Total Pieces',
                  value: _number(totalPcs),
                  icon: Icons.widgets_outlined,
                ),
                ReportSummaryItem(
                  title: 'Days Elapsed',
                  value: '${report.daysElapsed}/${report.days}',
                  icon: Icons.calendar_today_outlined,
                ),
              ],
              columns: const ['Date', 'Total Packs', 'Total Pieces'],
              rows: report.rows.map((row) {
                return [
                  row.date,
                  _number(row.totalPacks),
                  _number(row.totalPcs),
                ];
              }).toList(),
              onRefresh: () => ref.invalidate(provider),
            );
          },
        );
  }

  // =========================================
  // 2. MTD PRODUCTION BY SKU
  // =========================================

  Widget _mtdSkuReport(WidgetRef ref) {
    final filter = MtdReportFilter(year: year, month: month);

    final provider = productionMtdBySkuProvider(filter);

    return ref
        .watch(provider)
        .when(
          loading: _loading,
          error: (error, stack) =>
              _error(error, () => ref.invalidate(provider)),
          data: (report) {
            final totalPcs = report.rows.fold<int>(
              0,
              (sum, row) => sum + row.totalPcs,
            );

            return _reportContent(
              company: report.company,
              series: report.series,
              dataAsOf: report.dataAsOf,
              summary: [
                ReportSummaryItem(
                  title: 'Total Pieces',
                  value: _number(totalPcs),
                  icon: Icons.widgets_outlined,
                ),
                ReportSummaryItem(
                  title: 'Total SKUs',
                  value: report.rows.length.toString(),
                  icon: Icons.inventory_2_outlined,
                ),
                ReportSummaryItem(
                  title: 'Days Elapsed',
                  value: '${report.daysElapsed}/${report.days}',
                  icon: Icons.calendar_today_outlined,
                ),
              ],
              columns: const ['SKU', 'Item Name', 'Avg. Pcs/Day', 'Total Pcs'],
              rows: report.rows.map((row) {
                return [
                  row.sku,
                  row.itemName,
                  _numberDouble(row.avgPcs),
                  _number(row.totalPcs),
                ];
              }).toList(),
              onRefresh: () => ref.invalidate(provider),
            );
          },
        );
  }

  // =========================================
  // 3. YTD MONTHLY REPORT
  // =========================================

  Widget _ytdReport(WidgetRef ref) {
    final filter = YtdReportFilter(
      year: year,
      monthFrom: monthFrom,
      monthTo: monthTo,
    );

    final provider = productionYtdProvider(filter);

    return ref
        .watch(provider)
        .when(
          loading: _loading,
          error: (error, stack) =>
              _error(error, () => ref.invalidate(provider)),
          data: (report) {
            final totalPacks = report.rows.fold<int>(
              0,
              (sum, row) => sum + row.totalPacks,
            );

            final totalPcs = report.rows.fold<int>(
              0,
              (sum, row) => sum + row.totalPcs,
            );

            return _reportContent(
              company: report.company,
              series: report.series,
              dataAsOf: report.dataAsOf,
              summary: [
                ReportSummaryItem(
                  title: 'Total Packs',
                  value: _number(totalPacks),
                  icon: Icons.inventory_2_outlined,
                ),
                ReportSummaryItem(
                  title: 'Total Pieces',
                  value: _number(totalPcs),
                  icon: Icons.widgets_outlined,
                ),
                ReportSummaryItem(
                  title: 'Months',
                  value: '${report.monthsElapsed}/${report.months}',
                  icon: Icons.calendar_month,
                ),
              ],
              columns: const ['Month', 'Total Packs', 'Total Pieces'],
              rows: report.rows.map((row) {
                return [
                  row.month,
                  _number(row.totalPacks),
                  _number(row.totalPcs),
                ];
              }).toList(),
              onRefresh: () => ref.invalidate(provider),
            );
          },
        );
  }

  // =========================================
  // 4. YTD PRODUCTION BY SKU
  // =========================================

  Widget _ytdSkuReport(WidgetRef ref) {
    final filter = YtdReportFilter(
      year: year,
      monthFrom: monthFrom,
      monthTo: monthTo,
    );

    final provider = productionYtdBySkuProvider(filter);

    return ref
        .watch(provider)
        .when(
          loading: _loading,
          error: (error, stack) =>
              _error(error, () => ref.invalidate(provider)),
          data: (report) {
            final totalPcs = report.rows.fold<int>(
              0,
              (sum, row) => sum + row.totalPcs,
            );

            return _reportContent(
              company: report.company,
              series: report.series,
              dataAsOf: report.dataAsOf,
              summary: [
                ReportSummaryItem(
                  title: 'Total Pieces',
                  value: _number(totalPcs),
                  icon: Icons.widgets_outlined,
                ),
                ReportSummaryItem(
                  title: 'Total SKUs',
                  value: report.rows.length.toString(),
                  icon: Icons.inventory_2_outlined,
                ),
                ReportSummaryItem(
                  title: 'Months',
                  value: '${report.monthsElapsed}/${report.months}',
                  icon: Icons.calendar_month,
                ),
              ],
              columns: const [
                'SKU',
                'Item Name',
                'Avg. Pcs/Month',
                'Total Pcs',
              ],
              rows: report.rows.map((row) {
                return [
                  row.sku,
                  row.itemName,
                  _numberDouble(row.avgPcs),
                  _number(row.totalPcs),
                ];
              }).toList(),
              onRefresh: () => ref.invalidate(provider),
            );
          },
        );
  }

  // =========================================
  // SHARED REPORT CONTENT
  // =========================================

  Widget _reportContent({
    required String company,
    required String series,
    required String dataAsOf,
    required List<ReportSummaryItem> summary,
    required List<String> columns,
    required List<List<String>> rows,
    required VoidCallback onRefresh,
  }) {
    return RefreshIndicator(
      onRefresh: () async {
        onRefresh();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          // COMPANY AND SERIES
          if (company.isNotEmpty || series.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                [
                  company,
                  series,
                ].where((value) => value.isNotEmpty).join(' • '),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          // SUMMARY CARDS
          ReportSummary(items: summary),

          const SizedBox(height: 18),

          // TABLE TITLE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Production Details',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),

              if (dataAsOf.isNotEmpty)
                Flexible(
                  child: Text(
                    'As of $dataAsOf',
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          // DATA TABLE
          ProductionReportTable(columns: columns, rows: rows),
        ],
      ),
    );
  }

  // =========================================
  // LOADING
  // =========================================

  Widget _loading() {
    return const Center(child: CircularProgressIndicator());
  }

  // =========================================
  // ERROR
  // =========================================

  Widget _error(Object error, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 45),

            const SizedBox(height: 12),

            const Text(
              'Failed to load production report',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(error.toString(), textAlign: TextAlign.center),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================
  // NUMBER FORMATTING
  // =========================================

  String _number(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }

  String _numberDouble(double value) {
    if (value == value.roundToDouble()) {
      return _number(value.toInt());
    }

    return value.toStringAsFixed(2);
  }
}
