part of 'dashboard_report_card.dart';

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
      0.0,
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

class DashboardMonthlyComparisonChart extends StatefulWidget {
  final List<DashboardMonthlyComparisonPoint> points;

  const DashboardMonthlyComparisonChart({super.key, required this.points});

  @override
  State<DashboardMonthlyComparisonChart> createState() =>
      _DashboardMonthlyComparisonChartState();
}

class _DashboardMonthlyComparisonChartState
    extends State<DashboardMonthlyComparisonChart> {
  static const _salesColor = Colors.green;
  static const _productionColor = Colors.blue;

  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.points.length - 1;
  }

  @override
  void didUpdateWidget(covariant DashboardMonthlyComparisonChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.points.isEmpty) {
      _selectedIndex = -1;
    } else if (_selectedIndex < 0 || _selectedIndex >= widget.points.length) {
      _selectedIndex = widget.points.length - 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) {
      return const _DashboardEmpty();
    }

    final maxValue = widget.points.fold<double>(0.0, (maximum, point) {
      final sales = point.salesValue.isFinite ? point.salesValue : 0.0;
      final production = point.productionValue.isFinite
          ? point.productionValue
          : 0.0;
      return [maximum, sales, production].reduce((a, b) => a > b ? a : b);
    });
    final scale = maxValue > 0 ? maxValue : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _legendItem(_salesColor, 'Sales'),
            const SizedBox(width: 16),
            _legendItem(_productionColor, 'Production'),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 180,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final contentWidth = widget.points.length * 42.0;
              final chartWidth = constraints.maxWidth > contentWidth
                  ? constraints.maxWidth
                  : contentWidth;
              final barAreaHeight = constraints.maxHeight - 30;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: chartWidth,
                  height: constraints.maxHeight,
                  child: Row(
                    children: List.generate(widget.points.length, (index) {
                      final point = widget.points[index];

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            setState(() => _selectedIndex = index);
                          },
                          child: Container(
                            decoration: index == _selectedIndex
                                ? BoxDecoration(
                                    color: const Color(0xFFF3F6FA),
                                    borderRadius: BorderRadius.circular(6),
                                  )
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 1,
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          _bar(
                                            point.salesValue,
                                            scale,
                                            barAreaHeight,
                                            _salesColor,
                                          ),
                                          const SizedBox(width: 3),
                                          _bar(
                                            point.productionValue,
                                            scale,
                                            barAreaHeight,
                                            _productionColor,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    height: 24,
                                    child: Text(
                                      point.axisLabel,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        height: 1.1,
                                        color: _dashboardMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              );
            },
          ),
        ),
        if (_selectedIndex >= 0)
          _selectedMonthCard(widget.points[_selectedIndex]),
      ],
    );
  }

  Widget _bar(double value, double maximum, double maxHeight, Color color) {
    final safeValue = value.isFinite && value > 0 ? value : 0.0;
    final rawHeight = maxHeight * safeValue / maximum;
    final height = safeValue == 0 ? 0.0 : (rawHeight < 2 ? 2.0 : rawHeight);

    return Container(
      width: 10,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: _dashboardText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _selectedMonthCard(DashboardMonthlyComparisonPoint point) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E6EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            point.monthLabel,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _dashboardText,
            ),
          ),
          const SizedBox(height: 8),
          _valueRow(_salesColor, 'Sales', point.salesValue),
          const SizedBox(height: 6),
          _valueRow(_productionColor, 'Production', point.productionValue),
        ],
      ),
    );
  }

  Widget _valueRow(Color color, String label, double value) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: _dashboardMuted),
          ),
        ),
        Text(
          '${_formatNumber(value)} pcs',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class DashboardMonthlyComparisonTable extends StatelessWidget {
  final List<DashboardMonthlyComparisonPoint> points;

  const DashboardMonthlyComparisonTable({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.2),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
      },
      border: TableBorder.all(color: const Color(0xFFE8E8E8), width: 0.5),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFFE6E6E6)),
          children: [
            _cell('Month', header: true),
            _cell('Sales pcs', header: true, right: true),
            _cell('Produced pcs', header: true, right: true),
          ],
        ),
        ...points.asMap().entries.map((entry) {
          final point = entry.value;
          return TableRow(
            decoration: BoxDecoration(
              color: entry.key.isEven ? const Color(0xFFF1F1F1) : Colors.white,
            ),
            children: [
              _cell(point.monthLabel),
              _cell(_formatNumber(point.salesValue), right: true),
              _cell(_formatNumber(point.productionValue), right: true),
            ],
          );
        }),
      ],
    );
  }

  Widget _cell(String value, {bool header = false, bool right = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Text(
        value,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          fontSize: 10,
          color: _dashboardText,
          fontWeight: header ? FontWeight.bold : FontWeight.w500,
        ),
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
      0.0,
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
