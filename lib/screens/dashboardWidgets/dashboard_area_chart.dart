import 'package:flutter/material.dart';

class DashboardAreaChart extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final Color areaColor;
  final String? dataAsOf;

  const DashboardAreaChart({
    super.key,
    required this.title,
    required this.subtitle,
    required this.values,
    required this.labels,
    required this.lineColor,
    required this.areaColor,
    this.dataAsOf,
  });

  String _formatNumber(double value) {
    final number = value.round().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < number.length; i++) {
      buffer.write(number[i]);

      final remaining = number.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final count = values.length < labels.length ? values.length : labels.length;

    final hasData =
        count > 0 &&
        values.take(count).any((value) => value.isFinite && value >= 0);

    final latestValue = hasData ? values.take(count).last : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E6EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF172033),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),

          const SizedBox(height: 12),

          Text(
            _formatNumber(latestValue),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172033),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            'Latest monthly total (PCS)',
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),

          const SizedBox(height: 12),

          if (!hasData)
            const SizedBox(
              height: 155,
              child: Center(
                child: Text(
                  'No chart data available',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            )
          else
            SizedBox(
              height: 155,
              width: double.infinity,
              child: CustomPaint(
                painter: _SmoothAreaChartPainter(
                  values: values.take(count).toList(),
                  labels: labels.take(count).toList(),
                  lineColor: lineColor,
                  areaColor: areaColor,
                ),
              ),
            ),

          if (dataAsOf != null && dataAsOf!.isNotEmpty) ...[
            const SizedBox(height: 7),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Data as of $dataAsOf',
                style: const TextStyle(fontSize: 9, color: Colors.grey),
              ),
            ),
          ],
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

  _SmoothAreaChartPainter({
    required this.values,
    required this.labels,
    required this.lineColor,
    required this.areaColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final count = values.length < labels.length ? values.length : labels.length;

    if (count == 0 || size.width <= 0 || size.height <= 0) {
      return;
    }

    const left = 5.0;
    const right = 5.0;
    const top = 10.0;
    const bottom = 27.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    if (chartWidth <= 0 || chartHeight <= 0) return;

    final chartValues = values.take(count).map((value) {
      return value.isFinite && value >= 0 ? value : 0.0;
    }).toList();

    final maxValue = chartValues.reduce((a, b) => a > b ? a : b);

    final safeMax = maxValue <= 0 ? 1.0 : maxValue;

    final points = <Offset>[];

    // CREATE DATA POINTS
    for (int i = 0; i < count; i++) {
      final x = count == 1
          ? left + chartWidth / 2
          : left + (chartWidth * i / (count - 1));

      final normalized = chartValues[i] / safeMax;

      final y = top + chartHeight * (1 - normalized);

      points.add(Offset(x, y));
    }

    // HORIZONTAL GRID LINES
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.13)
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = top + chartHeight * i / 3;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    // SMOOTH LINE
    final linePath = _createSmoothPath(points);

    // AREA UNDER THE LINE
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
      ).createShader(Rect.fromLTWH(left, top, chartWidth, chartHeight))
      ..style = PaintingStyle.fill;

    canvas.drawPath(areaPath, areaPaint);

    // DRAW LINE
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // LAST DATA POINT
    final lastPoint = points.last;

    canvas.drawCircle(lastPoint, 4, Paint()..color = Colors.white);

    canvas.drawCircle(lastPoint, 2.7, Paint()..color = lineColor);

    // DISPLAY EVERY MONTH LABEL
    _drawAllMonthLabels(
      canvas: canvas,
      points: points,
      chartWidth: chartWidth,
      count: count,
      size: size,
    );
  }

  // CREATE A SMOOTH CURVED LINE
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

  // DRAW ALL MONTHS, NOT JUST FIRST / MIDDLE / LAST
  void _drawAllMonthLabels({
    required Canvas canvas,
    required List<Offset> points,
    required double chartWidth,
    required int count,
    required Size size,
  }) {
    for (int i = 0; i < count; i++) {
      final monthLabel = _monthLabel(labels[i]);

      final textPainter = TextPainter(
        text: TextSpan(
          text: monthLabel,
          style: const TextStyle(fontSize: 8, color: Colors.grey),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();

      final x = points[i].dx - textPainter.width / 2;

      final safeX = x.clamp(0.0, size.width - textPainter.width);

      textPainter.paint(canvas, Offset(safeX, size.height - 16));
    }
  }

  String _monthLabel(String value) {
    // API format: 2026-01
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
        oldDelegate.areaColor != areaColor;
  }
}
