import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dashboardWidgets/dashboard_area_chart.dart';
import 'dashboardWidgets/dashboard_report_card.dart';

import 'salesWidgets/sales_report_widgets.dart';
import 'productionWidgets/production_report_table.dart';

import 'dashboard_fallback.dart';
import 'dashboard_helpers.dart';

class DashboardReportSections extends StatefulWidget {
  const DashboardReportSections({
    super.key,
    required this.fallback,
    required this.chartHeight,
    required this.salesMtdAsync,
    required this.salesMtdSkuAsync,
    required this.salesYtdAsync,
    required this.salesYtdSkuAsync,
    required this.productionMtdAsync,
    required this.productionMtdSkuAsync,
    required this.productionYtdAsync,
    required this.productionYtdSkuAsync,
    required this.salesMtdYear,
    required this.salesMtdMonth,
    required this.salesMtdSkuYear,
    required this.salesMtdSkuMonth,
    required this.salesYtdYear,
    required this.salesYtdMonthFrom,
    required this.salesYtdMonthTo,
    required this.salesYtdSkuYear,
    required this.salesYtdSkuMonthFrom,
    required this.salesYtdSkuMonthTo,
    required this.productionMtdYear,
    required this.productionMtdMonth,
    required this.productionMtdSkuYear,
    required this.productionMtdSkuMonth,
    required this.productionYtdYear,
    required this.productionYtdMonthFrom,
    required this.productionYtdMonthTo,
    required this.productionYtdSkuYear,
    required this.productionYtdSkuMonthFrom,
    required this.productionYtdSkuMonthTo,
    required this.onSalesMtdFilter,
    required this.onSalesMtdSkuFilter,
    required this.onSalesYtdFilter,
    required this.onSalesYtdSkuFilter,
    required this.onProductionMtdFilter,
    required this.onProductionMtdSkuFilter,
    required this.onProductionYtdFilter,
    required this.onProductionYtdSkuFilter,
    required this.onFallbackDate,
    required this.onRetrySalesMtd,
    required this.onRetrySalesMtdSku,
    required this.onRetrySalesYtd,
    required this.onRetrySalesYtdSku,
    required this.onRetryProductionMtd,
    required this.onRetryProductionMtdSku,
    required this.onRetryProductionYtd,
    required this.onRetryProductionYtdSku,
  });

  final DashboardFallbackTracker fallback;
  final double chartHeight;

  final AsyncValue<dynamic> salesMtdAsync;
  final AsyncValue<dynamic> salesMtdSkuAsync;
  final AsyncValue<dynamic> salesYtdAsync;
  final AsyncValue<dynamic> salesYtdSkuAsync;

  final AsyncValue<dynamic> productionMtdAsync;
  final AsyncValue<dynamic> productionMtdSkuAsync;
  final AsyncValue<dynamic> productionYtdAsync;
  final AsyncValue<dynamic> productionYtdSkuAsync;

  final int salesMtdYear;
  final int salesMtdMonth;
  final int salesMtdSkuYear;
  final int salesMtdSkuMonth;

  final int salesYtdYear;
  final int salesYtdMonthFrom;
  final int salesYtdMonthTo;

  final int salesYtdSkuYear;
  final int salesYtdSkuMonthFrom;
  final int salesYtdSkuMonthTo;

  final int productionMtdYear;
  final int productionMtdMonth;
  final int productionMtdSkuYear;
  final int productionMtdSkuMonth;

  final int productionYtdYear;
  final int productionYtdMonthFrom;
  final int productionYtdMonthTo;

  final int productionYtdSkuYear;
  final int productionYtdSkuMonthFrom;
  final int productionYtdSkuMonthTo;

  final ValueChanged<LayerLink> onSalesMtdFilter;
  final ValueChanged<LayerLink> onSalesMtdSkuFilter;
  final ValueChanged<LayerLink> onSalesYtdFilter;
  final ValueChanged<LayerLink> onSalesYtdSkuFilter;

  final ValueChanged<LayerLink> onProductionMtdFilter;
  final ValueChanged<LayerLink> onProductionMtdSkuFilter;
  final ValueChanged<LayerLink> onProductionYtdFilter;
  final ValueChanged<LayerLink> onProductionYtdSkuFilter;

  final void Function(String key, int year, int month) onFallbackDate;

  final VoidCallback onRetrySalesMtd;
  final VoidCallback onRetrySalesMtdSku;
  final VoidCallback onRetrySalesYtd;
  final VoidCallback onRetrySalesYtdSku;

  final VoidCallback onRetryProductionMtd;
  final VoidCallback onRetryProductionMtdSku;
  final VoidCallback onRetryProductionYtd;
  final VoidCallback onRetryProductionYtdSku;

  @override
  State<DashboardReportSections> createState() =>
      _DashboardReportSectionsState();
}

class _DashboardReportSectionsState extends State<DashboardReportSections> {
  int _selectedOverview = 0;
  static const _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String? _mtdDateRange({
    required String? dateFrom,
    required String? dateTo,
    required int year,
    required int month,
    String? dataAsOf,
  }) {
    final from = dateFrom?.trim();
    final to = dateTo?.trim();
    if (from != null && from.isNotEmpty && to != null && to.isNotEmpty) {
      return '${_formatDateValue(from)} – ${_formatDateValue(to)}';
    }

    if (year <= 0 || month < 1 || month > 12) return null;

    final start = DateTime(year, month, 1);
    var end = DateTime(year, month + 1, 0);
    final asOf = DateTime.tryParse(dataAsOf?.trim() ?? '');
    if (asOf != null && !asOf.isBefore(start) && asOf.isBefore(end)) {
      end = asOf;
    }
    return '${_formatDate(start)} – ${_formatDate(end)}';
  }

  String? _ytdDateRange({
    required int year,
    required int monthFrom,
    required int monthTo,
    required String? dataAsOf,
  }) {
    if (year <= 0 || monthFrom < 1 || monthTo > 12 || monthFrom > monthTo) {
      return null;
    }

    final start = DateTime(year, monthFrom, 1);
    var end = DateTime(year, monthTo + 1, 0);
    final asOf = DateTime.tryParse(dataAsOf?.trim() ?? '');
    if (asOf != null && !asOf.isBefore(start) && asOf.isBefore(end)) {
      end = asOf;
    }
    return '${_formatDate(start)} – ${_formatDate(end)}';
  }

  String _formatDateValue(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : _formatDate(date);
  }

  String _formatDate(DateTime date) {
    return '${_monthLabels[date.month - 1]} ${date.day}, ${date.year}';
  }

  // --------------------------------------------------
  // OVERVIEW TAB
  // --------------------------------------------------

  Widget _overviewTab({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected
                  ? const Color.fromARGB(255, 12, 105, 4)
                  : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected
                  ? const Color.fromARGB(255, 12, 105, 4)
                  : Colors.black54,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected
                    ? const Color.fromARGB(255, 12, 105, 4)
                    : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewTabs() {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _overviewTab(
            title: 'Sales Overview',
            icon: Icons.trending_up,
            selected: _selectedOverview == 0,
            onTap: () {
              setState(() => _selectedOverview = 0);
            },
          ),
          const SizedBox(width: 30),

          _overviewTab(
            title: 'Production Overview',
            icon: Icons.factory_outlined,
            selected: _selectedOverview == 1,
            onTap: () {
              setState(() => _selectedOverview = 1);
            },
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // AUTOMATIC FALLBACK
  // --------------------------------------------------

  void _scheduleFallback({
    required String key,
    required int year,
    required int month,
    required int monthFrom,
    required bool isYtd,
  }) {
    if (!widget.fallback.begin(key)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        widget.fallback.finish(key);
        return;
      }

      final nextDate = widget.fallback.previousDate(
        key: key,
        year: year,
        month: month,
        isYtd: isYtd,
        monthFrom: monthFrom,
      );

      if (nextDate != null) {
        widget.onFallbackDate(key, nextDate.year, nextDate.month);
      }

      widget.fallback.finish(key);
    });
  }

  // --------------------------------------------------
  // COMMON REPORT CARD
  // --------------------------------------------------

  Widget _reportCard({
    required String key,
    required String title,
    required String subtitle,
    required AsyncValue<dynamic> async,
    required List<dynamic> Function(dynamic report) getRows,
    required Widget Function(dynamic report, Widget filter, double bottomMargin)
    buildCard,
    required ValueChanged<LayerLink> onFilter,
    required VoidCallback onRetry,
    required int year,
    required int month,
    required int monthFrom,
    required bool isYtd,
    bool isLast = false,
  }) {
    final filter = DashboardFilterIcon(onTap: onFilter);
    final bottomMargin = isLast ? 4.0 : 14.0;

    return async.when(
      loading: () => DashboardReportCard(
        title: title,
        subtitle: subtitle,
        filter: filter,
        bottomMargin: bottomMargin,
        chart: const DashboardEmptyState(isLoading: true),
        details: const DashboardEmptyState(
          message: 'Report details are loading.',
          isLoading: true,
        ),
      ),
      error: (error, stack) {
        final exhausted =
            widget.fallback.attempts(key) >=
            DashboardFallbackTracker.maxAttempts;

        if (!exhausted) {
          _scheduleFallback(
            key: key,
            year: year,
            month: month,
            monthFrom: monthFrom,
            isYtd: isYtd,
          );
        }

        return DashboardReportCard(
          title: title,
          subtitle: subtitle,
          filter: filter,
          bottomMargin: bottomMargin,
          chart: DashboardEmptyState(
            message: exhausted
                ? 'No data found in the previous 12 periods.'
                : 'Searching previous periods for available data...',
            onRetry: exhausted ? onRetry : null,
          ),
          details: DashboardEmptyState(
            message: exhausted
                ? 'No report details are available.'
                : 'Searching previous periods for report details...',
            onRetry: exhausted ? onRetry : null,
          ),
        );
      },
      data: (report) {
        final rows = getRows(report);

        if (rows.isEmpty) {
          final exhausted =
              widget.fallback.attempts(key) >=
              DashboardFallbackTracker.maxAttempts;

          if (!exhausted) {
            _scheduleFallback(
              key: key,
              year: year,
              month: month,
              monthFrom: monthFrom,
              isYtd: isYtd,
            );
          }

          return DashboardReportCard(
            title: title,
            subtitle: subtitle,
            filter: filter,
            bottomMargin: bottomMargin,
            chart: DashboardEmptyState(
              message: exhausted
                  ? 'No data found in the previous 12 periods.'
                  : 'No data for this period. Checking previous periods...',
              onRetry: exhausted ? onRetry : null,
            ),
            details: DashboardEmptyState(
              message: exhausted
                  ? 'No report details are available.'
                  : 'Checking previous periods...',
              onRetry: exhausted ? onRetry : null,
            ),
          );
        }

        widget.fallback.reset(key);

        return buildCard(report, filter, bottomMargin);
      },
    );
  }

  // --------------------------------------------------
  // SALES OVERVIEW
  // --------------------------------------------------

  Widget _salesOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // SALES MTD OVERALL
        _reportCard(
          key: 'salesMtd',
          title: 'MTD Overall',
          subtitle: 'Sales pieces by day',
          async: widget.salesMtdAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onSalesMtdFilter,
          onRetry: widget.onRetrySalesMtd,
          year: widget.salesMtdYear,
          month: widget.salesMtdMonth,
          monthFrom: 1,
          isYtd: false,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'MTD Overall',
            subtitle: 'Sales pieces by day',
            bottomMargin: bottomMargin,
            dateRange: _mtdDateRange(
              dateFrom: r.dateFrom,
              dateTo: r.dateTo,
              year: widget.salesMtdYear,
              month: widget.salesMtdMonth,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardWeeklyBarChart(points: salesWeeklyPoints(r.rows)),
            details: SalesDynamicTable(rows: r.rows),
          ),
        ),

        // SALES MTD BY SKU
        _reportCard(
          key: 'salesMtdSku',
          title: 'MTD by SKU',
          subtitle: 'Products ranked by total pieces',
          async: widget.salesMtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onSalesMtdSkuFilter,
          onRetry: widget.onRetrySalesMtdSku,
          year: widget.salesMtdSkuYear,
          month: widget.salesMtdSkuMonth,
          monthFrom: 1,
          isYtd: false,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'MTD by SKU',
            subtitle: 'Products ranked by total pieces',
            bottomMargin: bottomMargin,
            dateRange: _mtdDateRange(
              dateFrom: r.dateFrom,
              dateTo: r.dateTo,
              year: widget.salesMtdSkuYear,
              month: widget.salesMtdSkuMonth,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardSkuBarChart(points: salesSkuPoints(r.rows)),
            details: SalesSkuTable(rows: r.rows, averageLabel: 'Avg pcs/day'),
          ),
        ),

        // SALES YTD OVERALL
        _reportCard(
          key: 'salesYtd',
          title: 'YTD Overall',
          subtitle: 'Monthly sales performance',
          async: widget.salesYtdAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onSalesYtdFilter,
          onRetry: widget.onRetrySalesYtd,
          year: widget.salesYtdYear,
          month: widget.salesYtdMonthTo,
          monthFrom: widget.salesYtdMonthFrom,
          isYtd: true,
          buildCard: (r, filter, bottomMargin) {
            final points = salesYtdPoints(r.rows);

            return DashboardReportCard(
              title: 'YTD Overall',
              subtitle: 'Monthly sales performance',
              bottomMargin: bottomMargin,
              dateRange: _ytdDateRange(
                year: r.year,
                monthFrom: r.monthFrom,
                monthTo: r.monthTo,
                dataAsOf: r.dataAsOf,
              ),
              filter: filter,
              chart: DashboardAreaChart(
                values: points.map((e) => e.value).toList(),
                labels: points.map((e) => e.label).toList(),
                lineColor: const Color(0xFF008577),
                areaColor: const Color(0xFF008577),
                dataAsOf: r.dataAsOf,
                height: widget.chartHeight,
              ),
              details: SalesMonthlyTable(rows: r.rows),
            );
          },
        ),

        // SALES YTD BY SKU
        _reportCard(
          key: 'salesYtdSku',
          title: 'YTD by SKU',
          subtitle: 'Products ranked by total pieces',
          async: widget.salesYtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onSalesYtdSkuFilter,
          onRetry: widget.onRetrySalesYtdSku,
          year: widget.salesYtdSkuYear,
          month: widget.salesYtdSkuMonthTo,
          monthFrom: widget.salesYtdSkuMonthFrom,
          isYtd: true,
          isLast: true,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'YTD by SKU',
            subtitle: 'Products ranked by total pieces',
            bottomMargin: bottomMargin,
            dateRange: _ytdDateRange(
              year: r.year,
              monthFrom: r.monthFrom,
              monthTo: r.monthTo,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardSkuBarChart(points: salesSkuPoints(r.rows)),
            details: SalesSkuTable(rows: r.rows, averageLabel: 'Avg pcs/month'),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // PRODUCTION OVERVIEW
  // --------------------------------------------------

  Widget _productionOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // PRODUCTION MTD OVERALL
        _reportCard(
          key: 'productionMtd',
          title: 'MTD Overall',
          subtitle: 'Production pieces by day',
          async: widget.productionMtdAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onProductionMtdFilter,
          onRetry: widget.onRetryProductionMtd,
          year: widget.productionMtdYear,
          month: widget.productionMtdMonth,
          monthFrom: 1,
          isYtd: false,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'MTD Overall',
            subtitle: 'Production pieces by day',
            bottomMargin: bottomMargin,
            dateRange: _mtdDateRange(
              dateFrom: r.dateFrom,
              dateTo: r.dateTo,
              year: widget.productionMtdYear,
              month: widget.productionMtdMonth,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardWeeklyBarChart(
              points: productionWeeklyPoints(r.rows),
            ),
            details: ProductionReportTable(
              columns: const ['Date', 'Total Packs', 'Total Pieces'],
              rows: r.rows
                  .map<List<String>>(
                    (row) => <String>[
                      row.date.toString(),
                      row.totalPacks.toString(),
                      row.totalPcs.toString(),
                    ],
                  )
                  .toList(),
            ),
          ),
        ),

        // PRODUCTION MTD BY SKU
        _reportCard(
          key: 'productionMtdSku',
          title: 'MTD by SKU',
          subtitle: 'Products ranked by total pieces',
          async: widget.productionMtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onProductionMtdSkuFilter,
          onRetry: widget.onRetryProductionMtdSku,
          year: widget.productionMtdSkuYear,
          month: widget.productionMtdSkuMonth,
          monthFrom: 1,
          isYtd: false,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'MTD by SKU',
            subtitle: 'Products ranked by total pieces',
            bottomMargin: bottomMargin,
            dateRange: _mtdDateRange(
              dateFrom: r.dateFrom,
              dateTo: r.dateTo,
              year: widget.productionMtdSkuYear,
              month: widget.productionMtdSkuMonth,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardSkuBarChart(points: productionSkuPoints(r.rows)),
            details: ProductionReportTable(
              columns: const ['SKU', 'Item Name', 'Avg. Pcs/Day', 'Total Pcs'],
              rows: r.rows
                  .map<List<String>>(
                    (row) => <String>[
                      row.sku.toString(),
                      row.itemName.toString(),
                      row.avgPcs.toString(),
                      row.totalPcs.toString(),
                    ],
                  )
                  .toList(),
            ),
          ),
        ),

        // PRODUCTION YTD OVERALL
        _reportCard(
          key: 'productionYtd',
          title: 'YTD Overall',
          subtitle: 'Monthly production performance',
          async: widget.productionYtdAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onProductionYtdFilter,
          onRetry: widget.onRetryProductionYtd,
          year: widget.productionYtdYear,
          month: widget.productionYtdMonthTo,
          monthFrom: widget.productionYtdMonthFrom,
          isYtd: true,
          buildCard: (r, filter, bottomMargin) {
            final points = productionYtdPoints(r.rows);

            return DashboardReportCard(
              title: 'YTD Overall',
              subtitle: 'Monthly production performance',
              bottomMargin: bottomMargin,
              dateRange: _ytdDateRange(
                year: r.year,
                monthFrom: r.monthFrom,
                monthTo: r.monthTo,
                dataAsOf: r.dataAsOf,
              ),
              filter: filter,
              chart: DashboardAreaChart(
                values: points.map((e) => e.value).toList(),
                labels: points.map((e) => e.label).toList(),
                lineColor: const Color(0xFF2878C7),
                areaColor: const Color(0xFF2878C7),
                dataAsOf: r.dataAsOf,
                height: widget.chartHeight,
              ),
              details: ProductionReportTable(
                columns: const ['Month', 'Total Packs', 'Total Pieces'],
                rows: r.rows
                    .map<List<String>>(
                      (row) => <String>[
                        row.month.toString(),
                        row.totalPacks.toString(),
                        row.totalPcs.toString(),
                      ],
                    )
                    .toList(),
              ),
            );
          },
        ),

        // PRODUCTION YTD BY SKU
        _reportCard(
          key: 'productionYtdSku',
          title: 'YTD by SKU',
          subtitle: 'Products ranked by total pieces',
          async: widget.productionYtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onProductionYtdSkuFilter,
          onRetry: widget.onRetryProductionYtdSku,
          year: widget.productionYtdSkuYear,
          month: widget.productionYtdSkuMonthTo,
          monthFrom: widget.productionYtdSkuMonthFrom,
          isYtd: true,
          isLast: true,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'YTD by SKU',
            subtitle: 'Products ranked by total pieces',
            bottomMargin: bottomMargin,
            dateRange: _ytdDateRange(
              year: r.year,
              monthFrom: r.monthFrom,
              monthTo: r.monthTo,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardSkuBarChart(points: productionSkuPoints(r.rows)),
            details: ProductionReportTable(
              columns: const [
                'SKU',
                'Item Name',
                'Avg. Pcs/Month',
                'Total Pcs',
              ],
              rows: r.rows
                  .map<List<String>>(
                    (row) => <String>[
                      row.sku.toString(),
                      row.itemName.toString(),
                      row.avgPcs.toString(),
                      row.totalPcs.toString(),
                    ],
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // MAIN BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _overviewTabs(),

        if (_selectedOverview == 0) _salesOverview() else _productionOverview(),
      ],
    );
  }
}
