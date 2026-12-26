part of 'dashboard_report_card.dart';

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

  static const double _axisWidth = 42;
  static const double _chartHeight = 180;

  int _selectedIndex = -1;

  @override
  void didUpdateWidget(covariant DashboardMonthlyComparisonChart oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.points.isEmpty || _selectedIndex >= widget.points.length) {
      _selectedIndex = -1;
    }
  }

  // Y-axis formatting: 1,000 = 1K, 10,000 = 10K.
  String _formatAxisValue(double value) {
    if (value.abs() >= 1000) {
      final thousands = value / 1000;

      final formatted = thousands == thousands.roundToDouble()
          ? thousands.toInt().toString()
          : thousands.toStringAsFixed(1);

      return '${formatted}K';
    }

    return value.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) {
      return const _DashboardEmpty();
    }

    final maxValue = widget.points.fold<double>(0, (maximum, point) {
      final sales = point.salesValue.isFinite && point.salesValue > 0
          ? point.salesValue
          : 0.0;

      final production =
          point.productionValue.isFinite && point.productionValue > 0
          ? point.productionValue
          : 0.0;

      return [maximum, sales, production].reduce((a, b) => a > b ? a : b);
    });

    final scale = maxValue > 0 ? maxValue : 1.0;

    final axisValues = List.generate(5, (index) => scale * (4 - index) / 4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // LEGEND
        Row(
          children: [
            _legendItem(_salesColor, 'Sales'),
            const SizedBox(width: 16),
            _legendItem(_productionColor, 'Production'),
          ],
        ),

        const SizedBox(height: 8),

        SizedBox(
          height: _chartHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final viewportWidth = constraints.maxWidth - _axisWidth;

              const double pointWidth = 42.0;

              final contentWidth = widget.points.length * pointWidth;

              final chartWidth = viewportWidth > contentWidth
                  ? viewportWidth
                  : contentWidth;

              final barAreaHeight = constraints.maxHeight - 30;

              const tooltipHeight = 78.0;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==================================
                  // FIXED LEFT Y-AXIS
                  // OUTSIDE HORIZONTAL SCROLL
                  // ==================================
                  SizedBox(
                    width: _axisWidth,
                    height: barAreaHeight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final value in axisValues)
                          Text(
                            _formatAxisValue(value),
                            style: const TextStyle(
                              fontSize: 9,
                              color: _dashboardMuted,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // ==================================
                  // SCROLLABLE CHART AREA
                  // ONLY BARS AND GRID SCROLL
                  // ==================================
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: chartWidth,
                        height: constraints.maxHeight,
                        child: Stack(
                          children: [
                            // GRID LINES
                            Positioned.fill(
                              bottom: 30,
                              child: CustomPaint(
                                painter: _MonthlyComparisonGridPainter(),
                              ),
                            ),

                            // MONTHLY BARS
                            Row(
                              children: List.generate(widget.points.length, (
                                index,
                              ) {
                                final point = widget.points[index];

                                return SizedBox(
                                  width: chartWidth / widget.points.length,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      setState(() {
                                        _selectedIndex = index;
                                      });
                                    },
                                    child: Container(
                                      decoration: index == _selectedIndex
                                          ? BoxDecoration(
                                              color: const Color(0xFFF3F6FA),
                                              borderRadius:
                                                  BorderRadius.circular(6),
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
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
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

                            // SELECTED MONTH TOOLTIP
                            if (_selectedIndex >= 0)
                              Builder(
                                builder: (context) {
                                  final point = widget.points[_selectedIndex];

                                  final centerX =
                                      chartWidth *
                                      (_selectedIndex + 0.5) /
                                      widget.points.length;

                                  final tooltipWidth = chartWidth < 168
                                      ? chartWidth - 8
                                      : 160.0;

                                  final value =
                                      [point.salesValue, point.productionValue]
                                          .where((value) {
                                            return value.isFinite;
                                          })
                                          .fold<double>(
                                            0,
                                            (maximum, value) => value > maximum
                                                ? value
                                                : maximum,
                                          );

                                  final tooltipTop =
                                      (barAreaHeight -
                                              barAreaHeight * value / scale -
                                              tooltipHeight -
                                              8)
                                          .clamp(
                                            4.0,
                                            constraints.maxHeight -
                                                tooltipHeight -
                                                4,
                                          )
                                          .toDouble();

                                  return Stack(
                                    children: [
                                      // SELECTED BAR INDICATOR
                                      Positioned(
                                        left: centerX,
                                        top: 0,
                                        height: barAreaHeight,
                                        child: Container(
                                          width: 1,
                                          color: const Color(0x662878C7),
                                        ),
                                      ),

                                      // TOOLTIP CARD
                                      Positioned(
                                        left: (centerX - tooltipWidth / 2)
                                            .clamp(
                                              4.0,
                                              chartWidth - tooltipWidth - 4,
                                            )
                                            .toDouble(),
                                        top: tooltipTop,
                                        width: tooltipWidth,
                                        child: _selectedMonthCard(point),
                                      ),
                                    ],
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  // ============================================
  // BAR
  // ============================================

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

  // ============================================
  // LEGEND
  // ============================================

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

  // ============================================
  // SELECTED MONTH CARD
  // ============================================

  Widget _selectedMonthCard(DashboardMonthlyComparisonPoint point) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E6EF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            point.monthLabel,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: _dashboardText,
            ),
          ),
          const SizedBox(height: 5),
          _valueRow(_salesColor, 'Sales', point.salesValue),
          const SizedBox(height: 3),
          _valueRow(_productionColor, 'Production', point.productionValue),
        ],
      ),
    );
  }

  // ============================================
  // TOOLTIP VALUES
  // ============================================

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
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: _dashboardMuted),
        ),
        const SizedBox(width: 6),
        Text(
          '${_formatNumber(value)} packs',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ============================================
// MONTHLY COMPARISON GRID
// ============================================

class _MonthlyComparisonGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE5EAF0)
      ..strokeWidth = 1;

    // HORIZONTAL GRID LINES
    for (var index = 0; index < 5; index++) {
      final y = size.height * index / 4;

      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MonthlyComparisonGridPainter oldDelegate) {
    return false;
  }
}

// ============================================
// MONTHLY COMPARISON TABLE
// ============================================

class DashboardMonthlyComparisonTable extends StatelessWidget {
  final List<DashboardMonthlyComparisonPoint> points;

  const DashboardMonthlyComparisonTable({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return DashboardExpandablePeriodTable(
      columns: const ['Month', 'Sales packs', 'Produced packs'],
      rows: points
          .map(
            (point) => [
              point.monthLabel,
              _formatNumber(point.salesValue),
              _formatNumber(point.productionValue),
            ],
          )
          .toList(),
      summary: const [],
    );
  }
}
