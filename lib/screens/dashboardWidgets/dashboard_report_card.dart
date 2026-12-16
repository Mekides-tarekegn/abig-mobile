import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
part 'dashboard_report_charts.dart';
part 'dashboard_report_tables.dart';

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
            final firstColumnWidth = columnCount == 1
                ? availableWidth
                : availableWidth < 240
                ? availableWidth * 0.55
                : 180.0;
            final otherColumnWidth = columnCount > 1
                ? (availableWidth - firstColumnWidth) / (columnCount - 1)
                : 0.0;
            final tableWidth = columnCount == 1 && availableWidth < 180
                ? 180.0
                : availableWidth;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  children: [
                    _periodRow(
                      columns,
                      firstColumnWidth,
                      otherColumnWidth,
                      tableWidth,
                      isHeader: true,
                    ),
                    ...List.generate(rows.length, (rowIndex) {
                      return _periodRow(
                        rows[rowIndex],
                        firstColumnWidth,
                        otherColumnWidth,
                        tableWidth,
                      );
                    }),
                    if (summary.isNotEmpty)
                      _periodRow(
                        summary,
                        firstColumnWidth,
                        otherColumnWidth,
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
    double firstColumnWidth,
    double otherColumnWidth,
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
          final width = columns.length == 1
              ? tableWidth
              : index == 0
              ? firstColumnWidth
              : otherColumnWidth;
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
  final double totalPcs;

  const DashboardSkuPoint({required this.itemName, required this.totalPcs});
}

// ============================================
// DASHBOARD REPORT CARD
// ============================================

class DashboardReportCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String? dateRange;
  final Widget chart;
  final Widget details;
  final Widget? filter;
  final double bottomMargin;

  const DashboardReportCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.dateRange,
    required this.chart,
    required this.details,
    this.filter,
    this.bottomMargin = 14,
  });

  @override
  State<DashboardReportCard> createState() => _DashboardReportCardState();
}

class _DashboardReportCardState extends State<DashboardReportCard> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: widget.bottomMargin),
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
                        widget.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _dashboardText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: _dashboardMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                if (widget.filter != null) ...[
                  widget.filter!,
                  const SizedBox(width: 6),
                ],

                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    setState(() {
                      _showDetails = !_showDetails;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F5EF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _showDetails
                              ? Icons.bar_chart_rounded
                              : Icons.table_rows_rounded,
                          size: 14,
                          color: _dashboardGreen,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _showDetails ? 'View Chart' : 'View Details',
                          style: const TextStyle(
                            fontSize: 11,
                            color: _dashboardGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _showDetails
                  ? widget.details
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        widget.chart,
                        if (widget.dateRange != null &&
                            widget.dateRange!.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Data as of: ${widget.dateRange}',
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
