import 'package:flutter/material.dart';

import 'dashboard_report_card.dart';
import 'dashboard_pack_calculator.dart';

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

List<DashboardReportPoint> salesMtdPoints(
  List<Map<String, dynamic>> rows,
  int dayCount,
) {
  final totals = List<double>.filled(dayCount > 0 ? dayCount : 31, 0);

  for (final row in rows) {
    final day = dayFromDate(row['date']?.toString() ?? '');
    if (day < 1 || day > totals.length) continue;

    totals[day - 1] += dashboardNumber(row['total_packs']);
  }

  return List.generate(
    totals.length,
    (index) =>
        DashboardReportPoint(label: '${index + 1}', value: totals[index]),
  );
}

List<DashboardReportPoint> productionMtdPoints(
  List<dynamic> rows,
  int dayCount,
) {
  final totals = List<double>.filled(dayCount > 0 ? dayCount : 31, 0);

  for (final row in rows) {
    final day = dayFromDate(row.date.toString());
    if (day < 1 || day > totals.length) continue;

    totals[day - 1] += dashboardNumber(row.totalPacks);
  }

  return List.generate(
    totals.length,
    (index) =>
        DashboardReportPoint(label: '${index + 1}', value: totals[index]),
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
    final packs = calculateDashboardPacks(
      row.itemName.toString(),
      dashboardNumber(row.totalPcs),
    );
    return DashboardSkuPoint(
      itemName: row.itemName.toString(),
      totalPacks: packs ?? 0,
    );
  }).toList();
}

List<DashboardSkuPoint> productionSkuPoints(List<dynamic> rows) {
  return rows.map((row) {
    final packs = calculateDashboardPacks(
      row.itemName.toString(),
      dashboardNumber(row.totalPcs),
    );
    return DashboardSkuPoint(
      itemName: row.itemName.toString(),
      totalPacks: packs ?? 0,
    );
  }).toList();
}

List<DashboardReportPoint> salesYtdPoints(List<dynamic> rows) {
  return rows.map((row) {
    return DashboardReportPoint(
      label: row.month.toString(),
      value: dashboardNumber(row.totalPacks),
    );
  }).toList();
}

List<DashboardReportPoint> productionYtdPoints(List<dynamic> rows) {
  return rows.map((row) {
    return DashboardReportPoint(
      label: row.month.toString(),
      value: dashboardNumber(row.totalPacks),
    );
  }).toList();
}

double dashboardNumber(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
