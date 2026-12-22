part of 'dashboard_report_card.dart';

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
    this.valueColumn = 'Total packs',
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
                rows.fold<double>(0.0, (sum, row) => sum + row.value),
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

    final sorted = [...rows]..sort((a, b) => b.totalPacks.compareTo(a.totalPacks));

    return Table(
      columnWidths: const {0: FlexColumnWidth(2.3), 1: FlexColumnWidth(1)},
      border: TableBorder.all(color: const Color(0xFFE8E8E8), width: 0.5),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFF696868)),
          children: [
            _cell('Item name', header: true),
            _cell('Total packs', header: true, right: true),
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
              _cell(_formatNumber(row.totalPacks), right: true),
            ],
          );
        }),
        TableRow(
          decoration: const BoxDecoration(color: _dashboardGreen),
          children: [
            _cell('TOTAL', header: true),
            _cell(
              _formatNumber(
                rows.fold<double>(0.0, (sum, row) => sum + row.totalPacks),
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
