import 'package:flutter/material.dart';

class ProductionReportTable extends StatelessWidget {
  final List<String> columns;
  final List<List<String>> rows;

  const ProductionReportTable({
    super.key,
    required this.columns,
    required this.rows,
  });

  // MONTH NAMES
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

  // DATE FORMATTING (2026-11-4 -> 2026-Nov-4)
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

    final day = dateParts[2];
    return '$year-$monthName-$day';
  }

  // SAME COLORS AS SALES TABLE
  static const Color headerColor = Color.fromARGB(255, 105, 104, 104);
  static const Color headerTextColor = Colors.white;
  static const Color evenRowColor = Color(0xFFF5F1EF);
  static const Color oddRowColor = Colors.white;
  static const Color cellTextColor = Color(0xFF292524);

  // ITEM NAME COLUMN WIDTH
  static const double itemNameWidth = 180;

  @override
  Widget build(BuildContext context) {
    // REMOVE SKU COLUMN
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

            // GIVE ITEM NAME EXTRA WIDTH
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

                  // SAME HEIGHTS AS SALES TABLE
                  headingRowHeight: 38,
                  dataRowMinHeight: 36,
                  dataRowMaxHeight: 40,

                  dividerThickness: 0.5,

                  headingRowColor: const WidgetStatePropertyAll(headerColor),

                  // HEADER ALIGNMENT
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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

                  // DATA ROW ALIGNMENT AND DATE FORMATTING
                  rows: List.generate(visibleRows.length, (rowIndex) {
                    final row = visibleRows[rowIndex];

                    return DataRow(
                      color: WidgetStateProperty.resolveWith<Color?>((states) {
                        return rowIndex.isEven ? evenRowColor : oddRowColor;
                      }),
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
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.visible,
                                textAlign: index == 0
                                    ? TextAlign.left
                                    : index == columnCount - 1
                                    ? TextAlign.right
                                    : TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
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
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// EMPTY STATE

class ProductionEmptyState extends StatelessWidget {
  const ProductionEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey),
            SizedBox(height: 10),
            Text('No production records found'),
          ],
        ),
      ),
    );
  }
}
