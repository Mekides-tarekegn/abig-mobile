import 'package:flutter/material.dart';

import '../../models/sales_report_model.dart';
import '../dashboardWidgets/dashboard_pack_calculator.dart';

// =========================================================
// MONTH NAMES
// =========================================================

const List<String> salesMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

// =========================================================
// NUMBER FORMATTING
// =========================================================

String formatSalesNumber(num value) {
  return value
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
}

double _parseSalesNumber(String value) {
  return double.tryParse(value.replaceAll(',', '').trim()) ?? 0;
}

// =========================================================
// DATE FORMATTING
// =========================================================

String formatSalesDate(String value) {
  final dateParts = value.trim().split('-');

  if (dateParts.length < 2 || dateParts.length > 3) {
    return value;
  }

  final year = dateParts[0];
  final month = int.tryParse(dateParts[1]);

  if (month == null || month < 1 || month > 12) {
    return value;
  }

  final monthName = salesMonthNames[month - 1].substring(0, 3);

  if (dateParts.length == 2) {
    return '$year-$monthName';
  }

  return '$year-$monthName-${dateParts[2]}';
}

// =========================================================
// SUMMARY HELPERS
// =========================================================

const Color salesSummaryColor = Color.fromARGB(255, 5, 75, 5);

DataCell _salesSummaryCell(String value, {double fontSize = 12}) {
  return DataCell(
    Text(
      value,
      maxLines: 2,
      softWrap: true,
      overflow: TextOverflow.visible,
      style: TextStyle(
        fontSize: value == 'TOTAL' ? 12 : fontSize,
        fontWeight: FontWeight.bold,
        color: value == 'TOTAL' ? const Color(0xFF292524) : salesSummaryColor,
      ),
    ),
  );
}

// =========================================================
// REPORT INFORMATION
// =========================================================

class SalesReportInfo extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? date;

  const SalesReportInfo({
    super.key,
    required this.title,
    required this.subtitle,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.white)),
        if (date != null) ...[],
      ],
    );
  }
}

// =========================================================
// SECTION TITLE
// =========================================================

class SalesSectionTitle extends StatelessWidget {
  final String title;

  const SalesSectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}

// =========================================================
// SUMMARY CARD
// =========================================================

class SalesStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const SalesStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer
            .withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 21),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// =========================================================
// REUSABLE DATA TABLE
// =========================================================

class SalesReportDataTable extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final DataRow? summaryRow;
  final double numericValueFontSize;

  const SalesReportDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.summaryRow,
    this.numericValueFontSize = 12,
  });

  static const Color headerColor = Color(0xFFE6E6E6);

  static const Color headerTextColor = Color(0xFF292524);

  static const double itemNameWidth = 160;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const SalesEmptyState();
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;
            final columnCount = columns.length;

            final otherColumnWidth = columnCount > 1
                ? (availableWidth - itemNameWidth) / (columnCount - 1)
                : 0.0;

            final totalTableWidth = columnCount > 1
                ? availableWidth
                : availableWidth > itemNameWidth
                ? availableWidth
                : itemNameWidth;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: totalTableWidth,
                child: DataTable(
                  horizontalMargin: 6,
                  columnSpacing: 4,
                  headingRowHeight: 38,
                  dataRowMinHeight: 40,
                  dataRowMaxHeight: 44,
                  dividerThickness: 0.5,
                  headingRowColor: const WidgetStatePropertyAll(headerColor),

                  // HEADER
                  columns: List.generate(columnCount, (index) {
                    final currentWidth = columnCount == 1
                        ? totalTableWidth
                        : index == 0
                        ? itemNameWidth
                        : otherColumnWidth;

                    final alignment = index == 0
                        ? Alignment.centerLeft
                        : index == columnCount - 1
                        ? Alignment.centerRight
                        : Alignment.center;

                    final textAlignment = index == 0
                        ? TextAlign.left
                        : index == columnCount - 1
                        ? TextAlign.right
                        : TextAlign.center;

                    return DataColumn(
                      label: SizedBox(
                        width: currentWidth - 10,
                        child: DefaultTextStyle.merge(
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: headerTextColor,
                          ),
                          child: Align(
                            alignment: alignment,
                            child: Text(
                              _getColumnText(columns[index]),
                              textAlign: textAlignment,
                              maxLines: 2,
                              softWrap: true,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  // DATA ROWS + FINAL SUMMARY ROW
                  rows: [
                    ...List.generate(rows.length, (rowIndex) {
                      final originalRow = rows[rowIndex];

                      return DataRow(
                        color: const WidgetStatePropertyAll(Colors.white),
                        cells: List.generate(originalRow.cells.length, (index) {
                          final currentWidth = columnCount == 1
                              ? totalTableWidth
                              : index == 0
                              ? itemNameWidth
                              : otherColumnWidth;

                          final alignment = index == 0
                              ? Alignment.centerLeft
                              : index == originalRow.cells.length - 1
                              ? Alignment.centerRight
                              : Alignment.center;

                          return DataCell(
                            SizedBox(
                              width: currentWidth - 10,
                              child: Align(
                                alignment: alignment,
                                child: DefaultTextStyle.merge(
                                  style: TextStyle(
                                    fontSize: index > 0 ? 9 : 10,
                                    color: Color(0xFF292524),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  child: originalRow.cells[index].child,
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    }),

                    if (summaryRow != null)
                      DataRow(
                        color: const WidgetStatePropertyAll(headerColor),
                        cells: List.generate(summaryRow!.cells.length, (index) {
                          final currentWidth = columnCount == 1
                              ? totalTableWidth
                              : index == 0
                              ? itemNameWidth
                              : otherColumnWidth;

                          final alignment = index == 0
                              ? Alignment.centerLeft
                              : index == summaryRow!.cells.length - 1
                              ? Alignment.centerRight
                              : Alignment.center;

                          return DataCell(
                            SizedBox(
                              width: currentWidth - 10,
                              child: Align(
                                alignment: alignment,
                                child: summaryRow!.cells[index].child,
                              ),
                            ),
                          );
                        }),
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

  String _getColumnText(DataColumn column) {
    if (column.label is Text) {
      return (column.label as Text).data ?? '';
    }
    return '';
  }
}

// =========================================================
// MONTHLY TABLE
// =========================================================

class SalesMonthlyTable extends StatelessWidget {
  final List<SalesYtdRow> rows;

  const SalesMonthlyTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final totalPacks = rows.fold<double>(
      0.0,
      (sum, row) => sum + row.totalPacks,
    );

    final totalPcs = rows.fold<double>(0.0, (sum, row) => sum + row.totalPcs);

    return SalesReportDataTable(
      columns: const [
        DataColumn(label: Text('Month')),
        DataColumn(label: Text('Packs')),
        DataColumn(label: Text('Pieces')),
      ],
      rows: rows.map((row) {
        return DataRow(
          cells: [
            DataCell(Text(formatSalesDate(row.month))),
            DataCell(Text(formatSalesNumber(row.totalPacks))),
            DataCell(Text(formatSalesNumber(row.totalPcs))),
          ],
        );
      }).toList(),
      summaryRow: DataRow(
        cells: [
          _salesSummaryCell('TOTAL'),
          _salesSummaryCell(formatDashboardPackValue(totalPacks)),
          _salesSummaryCell(formatSalesNumber(totalPcs)),
        ],
      ),
    );
  }
}

// =========================================================
// SKU TABLE - WITHOUT SKU COLUMN
// =========================================================

class SalesSkuTable extends StatelessWidget {
  final List<SalesSkuRow> rows;
  final String averageLabel;
  final String? dataAsOf;

  const SalesSkuTable({
    super.key,
    required this.rows,
    required this.averageLabel,
    this.dataAsOf,
  });

  @override
  Widget build(BuildContext context) {
    final totalPcs = rows.fold<double>(0.0, (sum, row) => sum + row.totalPcs);
    final totalPacks = rows.fold<double>(
      0.0,
      (sum, row) =>
          sum + (calculateDashboardPacks(row.itemName, row.totalPcs) ?? 0),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesReportDataTable(
          numericValueFontSize: 9,
          columns: [
            const DataColumn(label: Text('Item name')),
            DataColumn(label: Text(averageLabel)),
            const DataColumn(label: Text('Total pcs')),
            const DataColumn(label: Text('Total packs')),
          ],
          rows: rows.map((row) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    row.itemName,
                    maxLines: 3,
                    softWrap: true,
                    overflow: TextOverflow.visible,
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
                DataCell(
                  Text(
                    formatSalesNumber(row.avgPcs),
                    maxLines: 2,
                    softWrap: true,
                  ),
                ),
                DataCell(
                  Text(
                    formatSalesNumber(row.totalPcs),
                    maxLines: 2,
                    softWrap: true,
                  ),
                ),
                DataCell(
                  Text(
                    formatDashboardPacks(row.itemName, row.totalPcs),
                    maxLines: 2,
                    softWrap: true,
                  ),
                ),
              ],
            );
          }).toList(),
          summaryRow: DataRow(
            cells: [
              _salesSummaryCell('TOTAL', fontSize: 10),
              _salesSummaryCell('', fontSize: 10),
              _salesSummaryCell(formatSalesNumber(totalPcs), fontSize: 10),
              _salesSummaryCell(formatSalesNumber(totalPacks), fontSize: 10),
            ],
          ),
        ),
        if (dataAsOf != null && dataAsOf!.trim().isNotEmpty) ...[
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Data as of: ${dataAsOf!.trim()}',
              style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
            ),
          ),
        ],
      ],
    );
  }
}

// =========================================================
// DYNAMIC MTD TABLE
// =========================================================

class SalesDynamicTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;

  const SalesDynamicTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const SalesEmptyState();
    }

    final columns = rows.first.keys.toList();

    final summaryCells = columns.map((key) {
      final normalizedKey = key.toLowerCase().replaceAll('_', '');

      if (key == columns.first) {
        return 'TOTAL';
      }

      if (!normalizedKey.contains('total')) {
        return '';
      }

      final total = rows.fold<double>(0.0, (sum, row) {
        return sum + _parseSalesNumber(row[key]?.toString() ?? '');
      });

      return formatSalesNumber(total);
    }).toList();

    return SalesReportDataTable(
      columns: columns.map((key) {
        return DataColumn(label: Text(key.replaceAll('_', ' ').toUpperCase()));
      }).toList(),
      rows: rows.map((row) {
        return DataRow(
          cells: columns.map((key) {
            final value = row[key];

            return DataCell(
              Text(
                value is num
                    ? formatSalesNumber(value)
                    : value is String
                    ? RegExp(r'^\d{4}-\d{1,2}(-\d{1,2})?$')
                              .hasMatch(value.trim())
                          ? formatSalesDate(value)
                          : value
                    : value?.toString() ?? '-',
              ),
            );
          }).toList(),
        );
      }).toList(),
      summaryRow: DataRow(cells: summaryCells.map(_salesSummaryCell).toList()),
    );
  }
}

// =========================================================
// LOADING STATE
// =========================================================

class SalesLoadingState extends StatelessWidget {
  const SalesLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

// =========================================================
// ERROR STATE
// =========================================================

class SalesErrorState extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const SalesErrorState({
    super.key,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 12),
            const Text(
              'Unable to load sales report for this date range',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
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
}

// =========================================================
// EMPTY STATE
// =========================================================

class SalesEmptyState extends StatelessWidget {
  const SalesEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 40, color: Colors.white),
            SizedBox(height: 10),
            Text('No sales records found'),
          ],
        ),
      ),
    );
  }
}

// =========================================================
// PULL TO REFRESH
// =========================================================

class SalesRefreshable extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;

  const SalesRefreshable({
    super.key,
    required this.child,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(onRefresh: onRefresh, child: child);
  }
}
