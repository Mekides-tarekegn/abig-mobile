import 'package:flutter/material.dart';

const Color _dashboardGreen = Color.fromARGB(255, 5, 75, 5);
const Color _dashboardText = Color(0xFF292524);
const Color _dashboardMuted = Color(0xFF777777);

class DashboardReportPoint {
  final String label;
  final double value;

  const DashboardReportPoint({required this.label, required this.value});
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
// WEEKLY MTD BAR CHART
// ============================================

class DashboardWeeklyBarChart extends StatelessWidget {
  final List<DashboardReportPoint> points;
  final double height;

  const DashboardWeeklyBarChart({
    super.key,
    required this.points,
    this.height = 190,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = points.fold<double>(
      0,
      (previous, point) => point.value > previous ? point.value : previous,
    );

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points.map((point) {
          final ratio = maxValue <= 0 ? 0.0 : point.value / maxValue;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    _formatNumber(point.value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: _dashboardMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: ratio.clamp(0.0, 1.0),
                        child: Container(
                          width: 25,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4C9B48),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    point.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      color: _dashboardText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ============================================
// SKU HORIZONTAL BAR CHART
// ============================================

class DashboardSkuBarChart extends StatelessWidget {
  final List<DashboardSkuPoint> points;
  final int limit;

  const DashboardSkuBarChart({super.key, required this.points, this.limit = 8});

  @override
  Widget build(BuildContext context) {
    final sorted = [...points]
      ..sort((a, b) => b.totalPcs.compareTo(a.totalPcs));

    final visible = sorted.take(limit).toList();

    final maxValue = visible.fold<double>(
      0,
      (previous, point) =>
          point.totalPcs > previous ? point.totalPcs : previous,
    );

    if (visible.isEmpty) {
      return const _DashboardEmpty();
    }

    return Column(
      children: visible.map((point) {
        final ratio = maxValue <= 0 ? 0.0 : point.totalPcs / maxValue;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      point.itemName.isEmpty ? 'Unnamed item' : point.itemName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _dashboardText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatNumber(point.totalPcs),
                    style: const TextStyle(
                      fontSize: 11,
                      color: _dashboardText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: ratio.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: const Color(0xFFEDF0ED),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF4C9B48),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ============================================
// GENERAL DETAILS TABLE
// ============================================

class DashboardDetailsTable extends StatelessWidget {
  final List<DashboardReportPoint> rows;
  final String firstColumn;
  final String valueColumn;

  const DashboardDetailsTable({
    super.key,
    required this.rows,
    this.firstColumn = 'Period',
    this.valueColumn = 'Total pcs',
  });

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const _DashboardEmpty();
    }

    return Table(
      columnWidths: const {0: FlexColumnWidth(2.2), 1: FlexColumnWidth(1)},
      border: TableBorder.all(color: const Color(0xFFE8E8E8), width: 0.5),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFF696868)),
          children: [
            _cell(firstColumn, header: true),
            _cell(valueColumn, header: true, right: true),
          ],
        ),
        ...rows.asMap().entries.map((entry) {
          final index = entry.key;
          final row = entry.value;

          return TableRow(
            decoration: BoxDecoration(
              color: index.isEven ? const Color(0xFFF5F1EF) : Colors.white,
            ),
            children: [
              _cell(row.label),
              _cell(_formatNumber(row.value), right: true),
            ],
          );
        }),
        TableRow(
          decoration: const BoxDecoration(color: _dashboardGreen),
          children: [
            _cell('TOTAL', header: true),
            _cell(
              _formatNumber(
                rows.fold<double>(0, (sum, row) => sum + row.value),
              ),
              header: true,
              right: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _cell(String value, {bool header = false, bool right = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
      child: Text(
        value,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          fontSize: 11,
          color: header ? Colors.white : _dashboardText,
          fontWeight: header ? FontWeight.bold : FontWeight.w500,
        ),
      ),
    );
  }
}

// ============================================
// SKU DETAILS TABLE
// ============================================

class DashboardSkuDetailsTable extends StatelessWidget {
  final List<DashboardSkuPoint> rows;

  const DashboardSkuDetailsTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const _DashboardEmpty();
    }

    final sorted = [...rows]..sort((a, b) => b.totalPcs.compareTo(a.totalPcs));

    return Table(
      columnWidths: const {0: FlexColumnWidth(2.3), 1: FlexColumnWidth(1)},
      border: TableBorder.all(color: const Color(0xFFE8E8E8), width: 0.5),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFF696868)),
          children: [
            _cell('Item name', header: true),
            _cell('Total pcs', header: true, right: true),
          ],
        ),
        ...sorted.asMap().entries.map((entry) {
          final index = entry.key;
          final row = entry.value;

          return TableRow(
            decoration: BoxDecoration(
              color: index.isEven ? const Color(0xFFF5F1EF) : Colors.white,
            ),
            children: [
              _cell(row.itemName),
              _cell(_formatNumber(row.totalPcs), right: true),
            ],
          );
        }),
        TableRow(
          decoration: const BoxDecoration(color: _dashboardGreen),
          children: [
            _cell('TOTAL', header: true),
            _cell(
              _formatNumber(
                rows.fold<double>(0, (sum, row) => sum + row.totalPcs),
              ),
              header: true,
              right: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _cell(String value, {bool header = false, bool right = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
      child: Text(
        value,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          fontSize: 11,
          color: header ? Colors.white : _dashboardText,
          fontWeight: header ? FontWeight.bold : FontWeight.w500,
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
