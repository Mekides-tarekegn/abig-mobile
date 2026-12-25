import 'package:flutter/material.dart';

class ProductionReportTable extends StatelessWidget {
  final List<String> columns;
  final List<List<String>> rows;

  const ProductionReportTable({
    super.key,
    required this.columns,
    required this.rows,
  });

  static const List<String> monthNames = [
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

  static const Color headerColor = Color(0xFFE6E6E6);
  static const Color headerTextColor = Color(0xFF292524);
  static const Color cellTextColor = Color(0xFF292524);
  static const Color summaryColor = Color.fromARGB(255, 5, 75, 5);

  static const double itemNameWidth = 130;

  static String formatProductionDate(String value) {
    final dateParts = value.trim().split('-');

    if (dateParts.length < 2 || dateParts.length > 3) {
      return value;
    }

    final year = dateParts[0];
    final month = int.tryParse(dateParts[1]);

    if (month == null || month < 1 || month > 12) {
      return value;
    }

    final monthName = monthNames[month - 1].substring(0, 3);

    if (dateParts.length == 2) {
      return '$year-$monthName';
    }

    return '$year-$monthName-${dateParts[2]}';
  }

  static String _formatNumber(double value) {
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

    return formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }

  static double _parseNumber(String value) {
    return double.tryParse(value.replaceAll(',', '').trim()) ?? 0;
  }

  bool _isTotalColumn(String column) {
    final name = column.toLowerCase().replaceAll(' ', '');

    return name.contains('total');
  }

  bool _isSkuValueColumn(String column) {
    final name = column.toLowerCase().replaceAll(' ', '').replaceAll('.', '');

    return name.contains('avgpcs') ||
        name.contains('totalpcs') ||
        name.contains('totalpacks');
  }

  @override
  Widget build(BuildContext context) {
    final skuIndex = columns.indexWhere(
      (column) => column.trim().toLowerCase() == 'sku',
    );

    final visibleColumns = columns
        .asMap()
        .entries
        .where((entry) => entry.key != skuIndex)
        .map((entry) => entry.value)
        .toList();

    final visibleRows = rows.map((row) {
      return row
          .asMap()
          .entries
          .where((entry) => entry.key != skuIndex)
          .map((entry) => entry.value)
          .toList();
    }).toList();

    if (visibleRows.isEmpty || visibleColumns.isEmpty) {
      return const ProductionEmptyState();
    }

    // BUILD THE FINAL SUMMARY ROW
    final summaryCells = List.generate(visibleColumns.length, (index) {
      if (index == 0) return 'TOTAL';

      if (!_isTotalColumn(visibleColumns[index])) {
        return '';
      }

      final total = visibleRows.fold<double>(0.0, (sum, row) {
        if (index >= row.length) return sum;
        return sum + _parseNumber(row[index]);
      });

      return _formatNumber(total);
    });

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
            final columnCount = visibleColumns.length;

            final otherColumnWidth = columnCount > 1
                ? (availableWidth - itemNameWidth) / (columnCount - 1)
                : 0.0;

            final totalTableWidth = columnCount > 1
                ? itemNameWidth + (otherColumnWidth * (columnCount - 1))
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

                  columns: List.generate(columnCount, (index) {
                    final currentWidth = columnCount == 1
                        ? totalTableWidth
                        : index == 0
                        ? itemNameWidth
                        : otherColumnWidth;

                    return DataColumn(
                      label: SizedBox(
                        width: currentWidth - 10,
                        child: Align(
                          alignment: index == 0
                              ? Alignment.centerLeft
                              : index == columnCount - 1
                              ? Alignment.centerRight
                              : Alignment.center,
                          child: Text(
                            visibleColumns[index],
                            maxLines: 2,
                            softWrap: true,
                            overflow: TextOverflow.visible,
                            textAlign: index == 0
                                ? TextAlign.left
                                : index == columnCount - 1
                                ? TextAlign.right
                                : TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: headerTextColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  rows: [
                    // NORMAL DATA ROWS
                    ...List.generate(visibleRows.length, (rowIndex) {
                      final row = visibleRows[rowIndex];

                      return DataRow(
                        color: const WidgetStatePropertyAll(Colors.white),
                        cells: List.generate(columnCount, (index) {
                          final value = index < row.length ? row[index] : '';

                          final currentWidth = columnCount == 1
                              ? totalTableWidth
                              : index == 0
                              ? itemNameWidth
                              : otherColumnWidth;

                          final formattedValue =
                              RegExp(r'^\d{4}-\d{1,2}(-\d{1,2})?$')
                                  .hasMatch(value.trim())
                              ? formatProductionDate(value)
                              : value;

                          return DataCell(
                            SizedBox(
                              width: currentWidth - 10,
                              child: Align(
                                alignment: index == 0
                                    ? Alignment.centerLeft
                                    : index == columnCount - 1
                                    ? Alignment.centerRight
                                    : Alignment.center,
                                child: Text(
                                  formattedValue,
                                  maxLines: index == 0 ? 3 : 2,
                                  softWrap: true,
                                  overflow: TextOverflow.visible,
                                  textAlign: index == 0
                                      ? TextAlign.left
                                      : index == columnCount - 1
                                      ? TextAlign.right
                                      : TextAlign.center,
                                  style: TextStyle(
                                    fontSize:
                                        _isSkuValueColumn(visibleColumns[index])
                                        ? 9
                                        : 10,
                                    color: cellTextColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    }),

                    DataRow(
                      color: const WidgetStatePropertyAll(headerColor),
                      cells: List.generate(columnCount, (index) {
                        final currentWidth = columnCount == 1
                            ? totalTableWidth
                            : index == 0
                            ? itemNameWidth
                            : otherColumnWidth;

                        return DataCell(
                          SizedBox(
                            width: currentWidth - 10,
                            child: Align(
                              alignment: index == 0
                                  ? Alignment.centerLeft
                                  : index == columnCount - 1
                                  ? Alignment.centerRight
                                  : Alignment.center,
                              child: Text(
                                summaryCells[index],
                                maxLines: 2,
                                softWrap: true,
                                overflow: TextOverflow.visible,
                                textAlign: index == 0
                                    ? TextAlign.left
                                    : index == columnCount - 1
                                    ? TextAlign.right
                                    : TextAlign.center,
                                style:
                                    TextStyle(
                                      fontSize:
                                          _isSkuValueColumn(
                                            visibleColumns[index],
                                          )
                                          ? 10
                                          : 12,
                                      fontWeight: FontWeight.bold,
                                    ).copyWith(
                                      color:
                                          index > 0 &&
                                              summaryCells[index].isNotEmpty
                                          ? summaryColor
                                          : cellTextColor,
                                    ),
                              ),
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
}

class ProductionEmptyState extends StatelessWidget {
  const ProductionEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined, size: 40, color: Colors.white),
            SizedBox(height: 10),
            Text('No production records found'),
          ],
        ),
      ),
    );
  }
}
