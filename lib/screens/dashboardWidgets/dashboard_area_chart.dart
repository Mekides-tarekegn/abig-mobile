import 'package:flutter/material.dart';

const double _chartLeftPadding = 40.0;

class DashboardAreaChart extends StatefulWidget {
  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final Color areaColor;
  final String? dataAsOf;
  final double height;
  final String totalLabel;
  final double pointWidth;
  final bool showColumns;
  final String? tooltipLabelPrefix;

  const DashboardAreaChart({
    super.key,
    required this.values,
    required this.labels,
    required this.lineColor,
    required this.areaColor,
    required this.height,
    this.dataAsOf,
    this.totalLabel = 'Yearly Grand Total (PACKS)',
    this.pointWidth = 0,
    this.showColumns = false,
    this.tooltipLabelPrefix,
  });

  @override
  State<DashboardAreaChart> createState() => _DashboardAreaChartState();
}

class _DashboardAreaChartState extends State<DashboardAreaChart> {
  int? selectedIndex;

  String _formatNumber(double value) {
    final number = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

    final parts = number.split('.');

    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

    return parts.length > 1 ? '$integerPart.${parts[1]}' : integerPart;
  }

  void _selectPoint(Offset position, double width) {
    final count = widget.values.length < widget.labels.length
        ? widget.values.length
        : widget.labels.length;

    if (count == 0) return;

    const left = _chartLeftPadding;
    const right = 5.0;

    final chartWidth = width - left - right;

    if (chartWidth <= 0) return;

    final localX = (position.dx - left).clamp(0.0, chartWidth);

    final index = count == 1
        ? 0
        : ((localX / chartWidth) * (count - 1)).round();

    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.values.length < widget.labels.length
        ? widget.values.length
        : widget.labels.length;

    final hasData =
        count > 0 &&
        widget.values.take(count).any((value) => value.isFinite && value >= 0);

    final yearlyTotal = hasData
        ? widget.values
              .take(count)
              .fold<double>(
                0.0,
                (total, value) =>
                    total + (value.isFinite && value >= 0 ? value : 0.0),
              )
        : 0.0;

    if (selectedIndex != null && selectedIndex! >= count) {
      selectedIndex = null;
    }

    return Container(
      height: widget.height,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E6EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatNumber(yearlyTotal),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 54, 50, 49),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            widget.totalLabel,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 73, 70, 69),
            ),
          ),

          const SizedBox(height: 6),

          if (!hasData)
            const Expanded(
              child: Center(
                child: Text(
                  'No chart data available',
                  style: TextStyle(
                    color: Color(0xFF292524),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chartWidth = widget.pointWidth > 0
                      ? (count * widget.pointWidth)
                            .clamp(constraints.maxWidth, double.infinity)
                            .toDouble()
                      : constraints.maxWidth;

                  final chart = SizedBox(
                    width: chartWidth,
                    child: LayoutBuilder(
                      builder: (context, chartConstraints) {
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,

                          onTapDown: (details) {
                            _selectPoint(
                              details.localPosition,
                              chartConstraints.maxWidth,
                            );
                          },

                          onHorizontalDragStart: widget.pointWidth > 0
                              ? null
                              : (details) {
                                  _selectPoint(
                                    details.localPosition,
                                    chartConstraints.maxWidth,
                                  );
                                },

                          onHorizontalDragUpdate: widget.pointWidth > 0
                              ? null
                              : (details) {
                                  _selectPoint(
                                    details.localPosition,
                                    chartConstraints.maxWidth,
                                  );
                                },

                          onTap: () {},

                          child: CustomPaint(
                            size: Size(
                              chartConstraints.maxWidth,
                              chartConstraints.maxHeight,
                            ),
                            painter: _SmoothAreaChartPainter(
                              values: widget.values.take(count).toList(),
                              labels: widget.labels.take(count).toList(),
                              lineColor: widget.lineColor,
                              areaColor: widget.areaColor,
                              showColumns: widget.showColumns,
                              tooltipLabelPrefix: widget.tooltipLabelPrefix,
                              selectedIndex: selectedIndex,
                            ),
                          ),
                        );
                      },
                    ),
                  );

                  if (widget.pointWidth > 0) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: chart,
                    );
                  }

                  return chart;
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SmoothAreaChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final Color areaColor;
  final bool showColumns;
  final String? tooltipLabelPrefix;
  final int? selectedIndex;

  _SmoothAreaChartPainter({
    required this.values,
    required this.labels,
    required this.lineColor,
    required this.areaColor,
    this.showColumns = false,
    this.tooltipLabelPrefix,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final count = values.length < labels.length ? values.length : labels.length;

    if (count == 0 || size.width <= 0 || size.height <= 0) {
      return;
    }

    const left = _chartLeftPadding;
    const right = 5.0;
    const top = 10.0;
    const bottom = 32.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    if (chartWidth <= 0 || chartHeight <= 0) return;

    final chartValues = values.take(count).map((value) {
      return value.isFinite && value >= 0 ? value : 0.0;
    }).toList();

    final maxValue = chartValues.reduce((a, b) => a > b ? a : b);

    final safeMax = maxValue <= 0 ? 1.0 : maxValue;

    final points = <Offset>[];

    for (int i = 0; i < count; i++) {
      final x = showColumns
          ? left + chartWidth * (i + 0.5) / count
          : count == 1
          ? left + chartWidth / 2
          : left + chartWidth * i / (count - 1);

      final y = top + chartHeight * (1 - chartValues[i] / safeMax);

      points.add(Offset(x, y));
    }

    // GRID LINES AND LEFT VERTICAL SCALE
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.18)
      ..strokeWidth = 1;

    for (int i = 0; i < 5; i++) {
      final fraction = i / 4;
      final y = top + chartHeight * fraction;

      // Horizontal grid line
      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      // Scale value
      final scaleValue = safeMax * (1 - fraction);

      final textPainter = TextPainter(
        text: TextSpan(
          text: _formatAxisValue(scaleValue),
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF777777),
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(left - textPainter.width - 8, y - textPainter.height / 2),
      );
    }

    if (showColumns) {
      final barWidth = (chartWidth / count * 0.62).clamp(4.0, 20.0);

      final baseline = top + chartHeight;
      final barPaint = Paint()..color = lineColor;

      for (final point in points) {
        if (point.dy >= baseline) continue;

        final barRect = RRect.fromRectAndRadius(
          Rect.fromLTRB(
            point.dx - barWidth / 2,
            point.dy,
            point.dx + barWidth / 2,
            baseline,
          ),
          const Radius.circular(3),
        );

        canvas.drawRRect(barRect, barPaint);
      }
    } else {
      // AREA
      final linePath = _createSmoothPath(points);

      final areaPath = Path.from(linePath)
        ..lineTo(points.last.dx, top + chartHeight)
        ..lineTo(points.first.dx, top + chartHeight)
        ..close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            areaColor.withValues(alpha: 0.25),
            areaColor.withValues(alpha: 0.04),
          ],
        ).createShader(Rect.fromLTWH(left, top, chartWidth, chartHeight));

      canvas.drawPath(areaPath, areaPaint);

      // MAIN LINE
      final linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(linePath, linePaint);
    }

    // SELECTED DATA POINTER
    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < points.length) {
      final index = selectedIndex!;
      final point = points[index];

      // VERTICAL INDICATOR
      final pointerPaint = Paint()
        ..color = lineColor.withValues(alpha: 0.65)
        ..strokeWidth = 1.5;

      canvas.drawLine(
        Offset(point.dx, top),
        Offset(point.dx, top + chartHeight),
        pointerPaint,
      );

      if (!showColumns) {
        // OUTER CIRCLE
        canvas.drawCircle(
          point,
          8,
          Paint()..color = lineColor.withValues(alpha: 0.20),
        );

        // WHITE CENTER
        canvas.drawCircle(point, 5, Paint()..color = Colors.grey.shade50);

        // INNER CIRCLE
        canvas.drawCircle(point, 3.5, Paint()..color = lineColor);
      }

      // TOOLTIP
      _drawTooltip(
        canvas: canvas,
        size: size,
        point: point,
        value: chartValues[index],
        label: tooltipLabelPrefix == null
            ? _monthLabel(labels[index])
            : '$tooltipLabelPrefix ${labels[index]}',
      );
    } else if (!showColumns) {
      // LAST DATA POINT
      final lastPoint = points.last;

      canvas.drawCircle(lastPoint, 4.5, Paint()..color = Colors.white);

      canvas.drawCircle(lastPoint, 3, Paint()..color = lineColor);
    }

    // MONTH LABELS
    _drawAllMonthLabels(canvas: canvas, points: points, size: size);
  }

  String _formatAxisValue(double value) {
    final absValue = value.abs();

    if (absValue >= 1000000) {
      final millions = value / 1000000;
      return '${_formatAxisDecimal(millions)}M';
    }

    if (absValue >= 1000) {
      final thousands = value / 1000;
      return '${_formatAxisDecimal(thousands)}K';
    }

    return value.round().toString();
  }

  String _formatAxisDecimal(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }

  void _drawTooltip({
    required Canvas canvas,
    required Size size,
    required Offset point,
    required double value,
    required String label,
  }) {
    final valueText = _formatNumber(value);

    final textPainter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$label\n',
            style: const TextStyle(
              color: Color.fromARGB(255, 119, 119, 119),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: valueText,
            style: const TextStyle(
              color: Color(0xFF292524),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();

    const padding = 9.0;

    final tooltipWidth = textPainter.width + padding * 2;
    final tooltipHeight = textPainter.height + padding * 2;

    var tooltipX = point.dx - tooltipWidth / 2;

    tooltipX = tooltipX.clamp(2.0, size.width - tooltipWidth - 2);

    var tooltipY = point.dy - tooltipHeight - 12;

    if (tooltipY < 2) {
      tooltipY = point.dy + 12;
    }

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tooltipX, tooltipY, tooltipWidth, tooltipHeight),
      const Radius.circular(7),
    );

    canvas.drawRRect(rect, Paint()..color = const Color(0xFFF5F1EF));

    textPainter.paint(canvas, Offset(tooltipX + padding, tooltipY + padding));
  }

  String _formatNumber(double value) {
    final number = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

    final parts = number.split('.');

    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

    return parts.length > 1 ? '$integerPart.${parts[1]}' : integerPart;
  }

  Path _createSmoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);

    if (points.length == 1) {
      path.lineTo(points.first.dx + 0.1, points.first.dy);

      return path;
    }

    for (int i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];

      final middleX = (current.dx + next.dx) / 2;
      final middleY = (current.dy + next.dy) / 2;

      path.quadraticBezierTo(current.dx, current.dy, middleX, middleY);

      if (i == points.length - 2) {
        path.quadraticBezierTo(next.dx, next.dy, next.dx, next.dy);
      }
    }

    return path;
  }

  void _drawAllMonthLabels({
    required Canvas canvas,
    required List<Offset> points,
    required Size size,
  }) {
    for (int i = 0; i < points.length; i++) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: _monthLabel(labels[i]),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color(0xFF292524),
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();

      final x = points[i].dx - textPainter.width / 2;

      final safeX = x.clamp(0.0, size.width - textPainter.width);

      textPainter.paint(canvas, Offset(safeX, size.height - 23));
    }
  }

  String _monthLabel(String value) {
    if (value.length >= 7 && value[4] == '-') {
      final month = int.tryParse(value.substring(5, 7));

      const names = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      if (month != null && month >= 1 && month <= 12) {
        return names[month - 1];
      }
    }

    return value;
  }

  @override
  bool shouldRepaint(covariant _SmoothAreaChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.labels != labels ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.areaColor != areaColor ||
        oldDelegate.showColumns != showColumns ||
        oldDelegate.tooltipLabelPrefix != tooltipLabelPrefix ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
