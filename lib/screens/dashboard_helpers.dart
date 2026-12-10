import 'package:flutter/material.dart';

import 'dashboardWidgets/dashboard_report_card.dart';

const Color dashboardGreen = Color.fromARGB(255, 5, 75, 5);

class DashboardFilterIcon extends StatefulWidget {
  final void Function(LayerLink, Rect) onTap;

  const DashboardFilterIcon({super.key, required this.onTap});

  @override
  State<DashboardFilterIcon> createState() => _DashboardFilterIconState();
}

class _DashboardFilterIconState extends State<DashboardFilterIcon> {
  final LayerLink _layerLink = LayerLink();

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Material(
        color: const Color(0xFFF0F5EF),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            final renderObject = context.findRenderObject();
            if (renderObject is! RenderBox) {
              throw StateError('Dashboard filter icon is not laid out.');
            }

            final topLeft = renderObject.localToGlobal(Offset.zero);
            widget.onTap(_layerLink, topLeft & renderObject.size);
          },
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(
              Icons.filter_list_rounded,
              color: dashboardGreen,
              size: 19,
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardEmptyState extends StatelessWidget {
  final String message;
  final bool isLoading;
  final VoidCallback? onRetry;

  const DashboardEmptyState({
    super.key,
    this.message = 'No data available for this period.',
    this.isLoading = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 130),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBFC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
            const CircularProgressIndicator(
              strokeWidth: 2,
              color: dashboardGreen,
            )
          else
            const Icon(Icons.cloud_off_outlined, color: Colors.white, size: 28),
          const SizedBox(height: 10),
          Text(
            isLoading ? 'Loading report data...' : message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

List<DashboardReportPoint> salesWeeklyPoints(List<Map<String, dynamic>> rows) {
  final totals = List<double>.filled(5, 0);

  for (final row in rows) {
    final day = dayFromDate(row['date']?.toString() ?? '');
    if (day < 1 || day > 31) continue;

    totals[weekBucket(day)] += dashboardNumber(row['total_pcs']);
  }

  return weeklyLabels(totals);
}

List<DashboardReportPoint> productionWeeklyPoints(List<dynamic> rows) {
  final totals = List<double>.filled(5, 0);

  for (final row in rows) {
    final day = dayFromDate(row.date.toString());
    if (day < 1 || day > 31) continue;

    totals[weekBucket(day)] += dashboardNumber(row.totalPcs);
  }

  return weeklyLabels(totals);
}

int weekBucket(int day) {
  if (day <= 7) return 0;
  if (day <= 14) return 1;
  if (day <= 21) return 2;
  if (day <= 28) return 3;
  return 4;
}

List<DashboardReportPoint> weeklyLabels(List<double> totals) {
  const labels = ['1–7', '8–14', '15–21', '22–28', '29+'];

  return List.generate(
    5,
    (index) => DashboardReportPoint(label: labels[index], value: totals[index]),
  );
}

int dayFromDate(String value) {
  final cleaned = value.trim();
  if (cleaned.isEmpty) return 0;

  final match = RegExp(r'(\d{1,2})$').firstMatch(cleaned);
  return int.tryParse(match?.group(1) ?? '') ?? 0;
}

List<DashboardSkuPoint> salesSkuPoints(List<dynamic> rows) {
  return rows.map((row) {
    return DashboardSkuPoint(
      itemName: row.itemName.toString(),
      totalPcs: dashboardNumber(row.totalPcs),
    );
  }).toList();
}

List<DashboardSkuPoint> productionSkuPoints(List<dynamic> rows) {
  return rows.map((row) {
    return DashboardSkuPoint(
      itemName: row.itemName.toString(),
      totalPcs: dashboardNumber(row.totalPcs),
    );
  }).toList();
}

List<DashboardReportPoint> salesYtdPoints(List<dynamic> rows) {
  return rows.map((row) {
    return DashboardReportPoint(
      label: row.month.toString(),
      value: dashboardNumber(row.totalPcs),
    );
  }).toList();
}

List<DashboardReportPoint> productionYtdPoints(List<dynamic> rows) {
  return rows.map((row) {
    return DashboardReportPoint(
      label: row.month.toString(),
      value: dashboardNumber(row.totalPcs),
    );
  }).toList();
}

double dashboardNumber(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
