import 'package:flutter/material.dart';

class ProductionReportTable extends StatelessWidget {
  final List<String> columns;
  final List<List<String>> rows;

  const ProductionReportTable({
    super.key,
    required this.columns,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 42,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            const Text(
              'No production records found',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            Text(
              'Try selecting a different date range.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 50,
          dataRowMinHeight: 48,
          dataRowMaxHeight: 60,
          horizontalMargin: 16,
          columnSpacing: 25,

          headingRowColor: WidgetStatePropertyAll(
            Theme.of(context).colorScheme.primaryContainer,
          ),

          columns: columns.map((column) {
            return DataColumn(
              label: Text(
                column,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            );
          }).toList(),

          rows: List.generate(rows.length, (index) {
            final row = rows[index];

            return DataRow(
              color: WidgetStateProperty.resolveWith<Color?>((states) {
                if (index.isEven) {
                  return Theme.of(context).colorScheme.surfaceContainerLow;
                }
                return null;
              }),

              cells: List.generate(columns.length, (columnIndex) {
                final value = columnIndex < row.length ? row[columnIndex] : '';

                return DataCell(
                  Text(value, style: const TextStyle(fontSize: 12)),
                );
              }),
            );
          }),
        ),
      ),
    );
  }
}
