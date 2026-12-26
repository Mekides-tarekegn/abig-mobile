import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

part 'dashboard_report_tables.dart';
part 'dashboard_monthly_comparison.dart';
part 'dashboard_sku_donut_chart.dart';

const Color _dashboardGreen = Color.fromARGB(255, 5, 75, 5);
const Color _dashboardText = Color(0xFF292524);
const Color _dashboardMuted = Color(0xFF777777);

class DashboardReportPoint {
  final String label;
  final double value;

  const DashboardReportPoint({required this.label, required this.value});
}

class DashboardMonthlyComparisonPoint {
  final String monthKey;
  final String monthLabel;
  final String axisLabel;
  final double salesValue;
  final double productionValue;

  const DashboardMonthlyComparisonPoint({
    required this.monthKey,
    required this.monthLabel,
    required this.axisLabel,
    required this.salesValue,
    required this.productionValue,
  });
}

class DashboardExpandablePeriodTable extends StatelessWidget {
  final List<String> columns;
  final List<List<String>> rows;
  final List<String> summary;

  const DashboardExpandablePeriodTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    if (columns.isEmpty || rows.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 1,
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;
            final columnCount = columns.length;
            final preferredColumnWidth = columnCount <= 3 ? 72.0 : 64.0;
            final tableWidth =
                availableWidth < columnCount * preferredColumnWidth
                ? columnCount * preferredColumnWidth
                : availableWidth;
            final equalColumnWidth = columnCount == 0
                ? 0.0
                : tableWidth / columnCount;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  children: [
                    _periodRow(
                      columns,
                      equalColumnWidth,
                      tableWidth,
                      isHeader: true,
                    ),
                    ...List.generate(rows.length, (rowIndex) {
                      return _periodRow(
                        rows[rowIndex],
                        equalColumnWidth,
                        tableWidth,
                      );
                    }),
                    if (summary.isNotEmpty)
                      _periodRow(
                        summary,
                        equalColumnWidth,
                        tableWidth,
                        isSummary: true,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _periodRow(
    List<String> values,
    double equalColumnWidth,
    double tableWidth, {
    bool isHeader = false,
    bool isSummary = false,
  }) {
    final backgroundColor = isHeader || isSummary
        ? const Color(0xFFE6E6E6)
        : Colors.white;

    return Container(
      width: tableWidth,
      constraints: BoxConstraints(minHeight: isHeader || isSummary ? 38 : 40),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: isSummary ? Colors.transparent : const Color(0xFFE8E8E8),
            width: 0.5,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: List.generate(columns.length, (index) {
          final width = equalColumnWidth;
          final value = index < values.length ? values[index] : '';
          final isFirst = index == 0;
          final isLast = index == columns.length - 1;
          final textColor = isHeader || isSummary
              ? isSummary && index > 0 && value.isNotEmpty
                    ? _dashboardGreen
                    : const Color(0xFF292524)
              : _dashboardText;

          return SizedBox(
            width: width,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Align(
                alignment: isFirst
                    ? Alignment.centerLeft
                    : isLast
                    ? Alignment.centerRight
                    : Alignment.center,
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: isFirst
                      ? TextAlign.left
                      : isLast
                      ? TextAlign.right
                      : TextAlign.center,
                  style: TextStyle(
                    fontSize: isHeader ? 11 : 12,
                    fontWeight: isHeader || isSummary
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class DashboardSkuPoint {
  final String itemName;
  final double totalPacks;

  const DashboardSkuPoint({required this.itemName, required this.totalPacks});
}

// ============================================
// DASHBOARD REPORT CARD
// ============================================

class DashboardReportCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? dateRange;
  final Widget chart;
  final Widget details;
  final Widget? filter;
  final double bottomMargin;
  final bool showDetails;

  const DashboardReportCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.dateRange,
    required this.chart,
    required this.details,
    this.filter,
    this.bottomMargin = 14,
    this.showDetails = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: bottomMargin),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EAF0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _dashboardText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: _dashboardMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                if (filter != null) ...[filter!, const SizedBox(width: 6)],
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: showDetails
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        details,
                        if (dateRange != null && dateRange!.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Data as of: $dateRange',
                              style: const TextStyle(
                                fontSize: 10,
                                color: _dashboardMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        chart,
                        if (dateRange != null && dateRange!.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Data as of: $dateRange',
                              style: const TextStyle(
                                fontSize: 10,
                                color: _dashboardMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// EMPTY DATA
// ============================================

class _DashboardEmpty extends StatelessWidget {
  const _DashboardEmpty();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 90,
      child: Center(
        child: Text(
          'No data available',
          style: TextStyle(fontSize: 12, color: _dashboardMuted),
        ),
      ),
    );
  }
}

// ============================================
// EXACT NUMBER FORMATTING
// ============================================

String _formatNumber(double value) {
  final number = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);

  final parts = number.split('.');
  final integerPart = parts[0];

  final formattedInteger = integerPart.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );

  return parts.length > 1 ? '$formattedInteger.${parts[1]}' : formattedInteger;
}
