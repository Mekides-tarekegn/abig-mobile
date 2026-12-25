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

  // Y-axis values: 1,000 = 1K, 10,000 = 10K.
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

              final contentWidth = widget.points.length * 42.0;

              final chartWidth = viewportWidth > contentWidth
                  ? viewportWidth
                  : contentWidth;

              final barAreaHeight = constraints.maxHeight - 30;

              const tooltipHeight = 78.0;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // FIXED LEFT Y-AXIS LABELS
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

                  // SCROLLABLE BAR CHART
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: chartWidth,
                        height: constraints.maxHeight,
                        child: Stack(
                          children: [
                            // GRID LINES AND X/Y AXES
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

                                return Expanded(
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
                                          .where((value) => value.isFinite)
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
                                      Positioned(
                                        left: centerX,
                                        top: 0,
                                        height: barAreaHeight,
                                        child: Container(
                                          width: 1,
                                          color: const Color(0x662878C7),
                                        ),
                                      ),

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

  // BAR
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

  // LEGEND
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

  // SELECTED MONTH CARD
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

  // TOOLTIP VALUES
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
// MONTHLY COMPARISON GRID AND AXES
// ============================================

class _MonthlyComparisonGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE5EAF0)
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = const Color(0xFF8793A0)
      ..strokeWidth = 1.5;

    // HORIZONTAL GRID LINES
    for (var index = 0; index < 5; index++) {
      final y = size.height * index / 4;

      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // VERTICAL Y-AXIS
    canvas.drawLine(const Offset(0, 0), Offset(0, size.height), axisPaint);

    // HORIZONTAL X-AXIS
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      axisPaint,
    );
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

// ============================================
// SKU DONUT CHART
// ============================================

class DashboardSkuDonutChart extends StatelessWidget {
  final List<DashboardSkuPoint> points;
  final int limit;

  const DashboardSkuDonutChart({
    super.key,
    required this.points,
    this.limit = 8,
  });

  static const _colors = [
    Color(0xFF4C9B48),
    Color(0xFF2878C7),
    Color(0xFFFFA726),
    Color(0xFF8E5CC2),
    Color(0xFF26A69A),
    Color(0xFFEF5350),
    Color(0xFF78909C),
    Color(0xFFEC407A),
  ];

  @override
  Widget build(BuildContext context) {
    final sorted = [...points]
      ..removeWhere(
        (point) => !point.totalPacks.isFinite || point.totalPacks <= 0,
      )
      ..sort((a, b) => b.totalPacks.compareTo(a.totalPacks));

    final visible = sorted.take(limit).toList();

    if (visible.isEmpty) {
      return const _DashboardEmpty();
    }

    final total = visible.fold<double>(
      0,
      (sum, point) => sum + point.totalPacks,
    );

    return SizedBox(
      height: 248,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final chartSize = (constraints.maxWidth - 72)
              .clamp(140.0, 200.0)
              .toDouble();

          return Stack(
            alignment: Alignment.center,
            children: [
              // SKU CALLOUT LABELS
              Positioned.fill(
                child: CustomPaint(
                  painter: _DashboardSkuCalloutPainter(
                    points: visible,
                    total: total,
                    colors: _colors,
                    chartRadius: chartSize / 2,
                  ),
                ),
              ),

              // DONUT
              SizedBox(
                width: chartSize,
                height: chartSize,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: chartSize * 0.29,
                    sections: [
                      for (var index = 0; index < visible.length; index++)
                        PieChartSectionData(
                          value: visible[index].totalPacks,
                          color: _colors[index % _colors.length],
                          radius: chartSize * 0.17,

                          // ACTUAL PACKS IN K
                          title: _formatPacksInK(visible[index].totalPacks),

                          titleStyle: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),

                          titlePositionPercentageOffset: 0.62,
                        ),
                    ],
                  ),
                ),
              ),

              // CENTER TOTAL
              SizedBox(
                width: 88,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _formatPacksInK(total),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: _dashboardText,
                        ),
                      ),
                    ),
                    const Text(
                      'Packs',
                      style: TextStyle(fontSize: 10, color: _dashboardMuted),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ============================================
// PACK FORMATTER FOR DONUT CHART
// ============================================

String _formatPacksInK(double value) {
  if (!value.isFinite) return '0';

  if (value.abs() >= 1000) {
    final thousands = value / 1000;

    final formatted = thousands == thousands.roundToDouble()
        ? thousands.toInt().toString()
        : thousands.toStringAsFixed(1);

    return '${formatted}K';
  }

  return _formatNumber(value);
}

// ============================================
// SKU DONUT CALLOUT PAINTER
// ============================================

class _DashboardSkuCalloutPainter extends CustomPainter {
  final List<DashboardSkuPoint> points;
  final double total;
  final List<Color> colors;
  final double chartRadius;

  const _DashboardSkuCalloutPainter({
    required this.points,
    required this.total,
    required this.colors,
    required this.chartRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);

    final outerRadius = chartRadius - 8;

    final labelWidth = ((size.width - chartRadius * 2 - 12) / 2)
        .clamp(32.0, 80.0)
        .toDouble();

    final left = <_DashboardSkuLabel>[];
    final right = <_DashboardSkuLabel>[];

    var startAngle = 0.0;

    for (var index = 0; index < points.length; index++) {
      final point = points[index];

      final sweepAngle = point.totalPacks / total * 2 * math.pi;

      final middleAngle = startAngle + sweepAngle / 2;

      final onRight = math.cos(middleAngle) >= 0;

      final label = _DashboardSkuLabel(
        index: index,
        name: point.itemName.isEmpty ? 'Unnamed item' : point.itemName,
        angle: middleAngle,
        naturalY: center.dy + math.sin(middleAngle) * outerRadius,
      );

      (onRight ? right : left).add(label);

      startAngle += sweepAngle;
    }

    _paintLabels(
      canvas,
      size,
      center,
      left,
      isLeft: true,
      labelWidth: labelWidth,
    );

    _paintLabels(
      canvas,
      size,
      center,
      right,
      isLeft: false,
      labelWidth: labelWidth,
    );
  }

  void _paintLabels(
    Canvas canvas,
    Size size,
    Offset center,
    List<_DashboardSkuLabel> labels, {
    required bool isLeft,
    required double labelWidth,
  }) {
    labels.sort((a, b) => a.naturalY.compareTo(b.naturalY));

    final spacing = size.height / (labels.length + 1);

    final linePaint = Paint()
      ..color = const Color(0xFF9AA3AA)
      ..strokeWidth = 1;

    final textLeft = isLeft ? 0.0 : size.width - labelWidth;

    final elbowX = isLeft ? labelWidth + 4 : size.width - labelWidth - 4;

    final endpointX = isLeft ? textLeft + labelWidth : textLeft;

    for (var position = 0; position < labels.length; position++) {
      final label = labels[position];

      final labelY = spacing * (position + 1);

      final anchor = Offset(
        center.dx + math.cos(label.angle) * (chartRadius - 6),
        center.dy + math.sin(label.angle) * (chartRadius - 6),
      );

      final lineColor = colors[label.index % colors.length];

      linePaint.color = lineColor;

      canvas
        ..drawLine(anchor, Offset(elbowX, labelY), linePaint)
        ..drawLine(
          Offset(elbowX, labelY),
          Offset(endpointX, labelY),
          linePaint,
        );

      final textPainter = TextPainter(
        text: TextSpan(
          text: label.name,
          style: const TextStyle(
            fontSize: 9,
            height: 1.1,
            color: _dashboardText,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: isLeft ? TextAlign.right : TextAlign.left,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: labelWidth);

      textPainter.paint(
        canvas,
        Offset(
          textLeft,
          (labelY - textPainter.height / 2).clamp(
            0.0,
            size.height - textPainter.height,
          ),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashboardSkuCalloutPainter oldDelegate) {
    return true;
  }
}

// ============================================
// SKU LABEL MODEL
// ============================================

class _DashboardSkuLabel {
  final int index;
  final String name;
  final double angle;
  final double naturalY;

  const _DashboardSkuLabel({
    required this.index,
    required this.name,
    required this.angle,
    required this.naturalY,
  });
}
