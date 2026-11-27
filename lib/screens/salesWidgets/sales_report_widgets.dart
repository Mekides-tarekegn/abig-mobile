import 'package:flutter/material.dart';

import '../../models/sales_report_model.dart';

// MONTH NAMES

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

// NUMBER FORMATTING

String formatSalesNumber(num value) {
  return value
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
}

// REPORT INFORMATION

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
        Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
        if (date != null) ...[],
      ],
    );
  }
}

// SECTION TITLE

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

// SUMMARY CARD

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

// REUSABLE DATA TABLE

class SalesReportDataTable extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;

  const SalesReportDataTable({
    super.key,
    required this.columns,
    required this.rows,
  });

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;
            final columnWidth = availableWidth / columns.length;

            return SizedBox(
              width: availableWidth,
              child: DataTable(
                horizontalMargin: 4,
                columnSpacing: 2,
                headingRowHeight: 28,
                dataRowMinHeight: 28,
                dataRowMaxHeight: 28,
                dividerThickness: 0.4,
                headingRowColor: WidgetStatePropertyAll(
                  Theme.of(context).colorScheme.primaryContainer,
                ),
                columns: columns.map((column) {
                  return DataColumn(
                    label: SizedBox(
                      width: columnWidth - 8,
                      child: DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer,
                        ),
                        child: column.label,
                      ),
                    ),
                  );
                }).toList(),
                rows: List.generate(rows.length, (index) {
                  final originalRow = rows[index];

                  return DataRow(
                    color: WidgetStateProperty.resolveWith<Color?>((states) {
                      if (index.isEven) {
                        return Theme.of(context)
                            .colorScheme
                            .surfaceContainerLow;
                      }
                      return null;
                    }),
                    cells: originalRow.cells.map((cell) {
                      return DataCell(
                        SizedBox(
                          width: columnWidth - 8,
                          child: DefaultTextStyle.merge(
                            style: const TextStyle(fontSize: 9),
                            child: cell.child,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
              ),
            );
          },
        ),
      ),
    );
  }
}

// MONTHLY TABLE

class SalesMonthlyTable extends StatelessWidget {
  final List<SalesYtdRow> rows;

  const SalesMonthlyTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return SalesReportDataTable(
      columns: const [
        DataColumn(label: Text('Month')),
        DataColumn(label: Text('Packs')),
        DataColumn(label: Text('Pieces')),
      ],
      rows: rows.map((row) {
        return DataRow(
          cells: [
            DataCell(Text(row.month)),
            DataCell(Text(formatSalesNumber(row.totalPacks))),
            DataCell(Text(formatSalesNumber(row.totalPcs))),
          ],
        );
      }).toList(),
    );
  }
}

// SKU TABLE

class SalesSkuTable extends StatelessWidget {
  final List<SalesSkuRow> rows;
  final String averageLabel;

  const SalesSkuTable({
    super.key,
    required this.rows,
    required this.averageLabel,
  });

  @override
  Widget build(BuildContext context) {
    return SalesReportDataTable(
      columns: [
        const DataColumn(label: Text('SKU')),
        const DataColumn(label: Text('Item name')),
        DataColumn(label: Text(averageLabel)),
        const DataColumn(label: Text('Total pcs')),
      ],
      rows: rows.map((row) {
        return DataRow(
          cells: [
            DataCell(Text(row.sku)),
            DataCell(
              Text(row.itemName, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            DataCell(Text(formatSalesNumber(row.avgPcs))),
            DataCell(Text(formatSalesNumber(row.totalPcs))),
          ],
        );
      }).toList(),
    );
  }
}

// DYNAMIC MTD TABLE

class SalesDynamicTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;

  const SalesDynamicTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SalesEmptyState();

    final columns = rows.first.keys.toList();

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
                    : value?.toString() ?? '-',
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}

// LOADING STATE

class SalesLoadingState extends StatelessWidget {
  const SalesLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

// ERROR STATE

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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 12),
            const Text(
              'Unable to load sales report',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(error.toString(), textAlign: TextAlign.center),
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

// EMPTY STATE

class SalesEmptyState extends StatelessWidget {
  const SalesEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 40, color: Colors.grey),
            SizedBox(height: 10),
            Text('No sales records found'),
          ],
        ),
      ),
    );
  }
}

// PULL TO REFRESH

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
