part of 'dashboard_report_card.dart';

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
              // ==================================
              // SKU CALLOUT LABELS
              // ==================================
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

              // ==================================
              // DONUT
              // ==================================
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

                          // Small values are displayed
                          // outside the donut.
                          // Larger values stay inside.
                          title: visible[index].totalPacks / total < 0.08
                              ? ''
                              : _formatPacksInK(visible[index].totalPacks),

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

              // ==================================
              // CENTER TOTAL
              // ==================================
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
// PACK FORMATTER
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

      final isSmallSlice = point.totalPacks / total < 0.08;

      final label = _DashboardSkuLabel(
        index: index,
        name: point.itemName.isEmpty ? 'Unnamed item' : point.itemName,
        valueText: isSmallSlice
            ? '${_formatPacksInK(point.totalPacks)} packs'
            : null,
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

  // ==========================================
  // PAINT LABELS AND ARROWS
  // ==========================================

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

      final elbow = Offset(elbowX, labelY);

      canvas
        ..drawLine(anchor, elbow, linePaint)
        ..drawLine(elbow, Offset(endpointX, labelY), linePaint);

      // ARROWHEAD
      final direction = anchor - elbow;
      final directionLength = direction.distance;

      if (directionLength > 0) {
        final unit = direction / directionLength;

        final perpendicular = Offset(-unit.dy, unit.dx);

        final arrowBase = anchor - unit * 5;

        final arrowPath = Path()
          ..moveTo(anchor.dx, anchor.dy)
          ..lineTo(
            arrowBase.dx + perpendicular.dx * 2.2,
            arrowBase.dy + perpendicular.dy * 2.2,
          )
          ..lineTo(
            arrowBase.dx - perpendicular.dx * 2.2,
            arrowBase.dy - perpendicular.dy * 2.2,
          )
          ..close();

        canvas.drawPath(
          arrowPath,
          Paint()
            ..color = lineColor
            ..style = PaintingStyle.fill,
        );
      }

      // LABEL TEXT
      final textPainter = TextPainter(
        text: TextSpan(
          text: label.name,
          style: const TextStyle(
            fontSize: 8.5,
            height: 1.0,
            color: _dashboardText,
            fontWeight: FontWeight.w500,
          ),
          children: label.valueText == null
              ? const []
              : [
                  TextSpan(
                    text: '\n${label.valueText}',
                    style: const TextStyle(
                      fontSize: 8.5,
                      height: 1.0,
                      color: _dashboardMuted,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
        ),
        textDirection: TextDirection.ltr,
        textAlign: isLeft ? TextAlign.right : TextAlign.left,
        maxLines: 3,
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
  final String? valueText;
  final double angle;
  final double naturalY;

  const _DashboardSkuLabel({
    required this.index,
    required this.name,
    required this.valueText,
    required this.angle,
    required this.naturalY,
  });
}
