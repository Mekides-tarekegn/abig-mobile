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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 32,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 6),
            const Text(
              'No production records found',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Try selecting a different date range.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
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

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: availableWidth,
                child: DataTable(
                  horizontalMargin: 6,
                  columnSpacing: 4,
                  headingRowHeight: 32,
                  dataRowMinHeight: 32,
                  dataRowMaxHeight: 32,
                  dividerThickness: 0.5,
                  headingRowColor: WidgetStatePropertyAll(
                    Theme.of(context).colorScheme.primaryContainer,
                  ),
                  columns: columns.map((column) {
                    return DataColumn(
                      label: Expanded(
                        child: Text(
                          column,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                  rows: List.generate(rows.length, (index) {
                    final row = rows[index];

                    return DataRow(
                      color: WidgetStateProperty.resolveWith<Color?>((states) {
                        if (index.isEven) {
                          return Theme.of(context)
                              .colorScheme
                              .surfaceContainerLow;
                        }
                        return null;
                      }),
                      cells: List.generate(columns.length, (columnIndex) {
                        final value = columnIndex < row.length
                            ? row[columnIndex]
                            : '';

                        return DataCell(
                          SizedBox(
                            width: (availableWidth / columns.length) - 10,
                            child: Text(
                              value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 10),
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
