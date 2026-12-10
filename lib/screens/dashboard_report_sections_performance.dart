part of 'dashboard_report_sections.dart';

extension _DashboardReportSectionsPerformance on _DashboardReportSectionsState {
  Widget _performancePlaceholder({
    required String message,
    bool isLoading = false,
    VoidCallback? onRetry,
  }) {
    final emptyState = DashboardEmptyState(
      message: message,
      isLoading: isLoading,
      onRetry: onRetry,
    );

    return DashboardReportCard(
      title: 'Monthly Performance',
      subtitle: 'Sales vs. production by month',
      chart: emptyState,
      details: emptyState,
      bottomMargin: 4,
    );
  }

  Widget _performanceOverview() {
    return widget.salesYtdAsync.when(
      loading: () => this._performancePlaceholder(
        message: 'Loading monthly performance...',
        isLoading: true,
      ),
      error: (error, stack) => this._performancePlaceholder(
        message: 'Unable to load monthly sales data.',
        onRetry: widget.onRetrySalesYtd,
      ),
      data: (salesReport) => widget.productionYtdAsync.when(
        loading: () => this._performancePlaceholder(
          message: 'Loading monthly performance...',
          isLoading: true,
        ),
        error: (error, stack) => this._performancePlaceholder(
          message: 'Unable to load monthly production data.',
          onRetry: widget.onRetryProductionYtd,
        ),
        data: (productionReport) {
          final points = this._monthlyComparisonPoints(
            salesReport.rows,
            productionReport.rows,
          );
          if (points.isEmpty) {
            return this._performancePlaceholder(
              message: 'No monthly sales and production data is available.',
            );
          }

          return DashboardReportCard(
            title: 'Monthly Performance',
            subtitle: 'Sales vs. production by month',
            chart: DashboardMonthlyComparisonChart(points: points),
            details: DashboardMonthlyComparisonTable(points: points),
            bottomMargin: 4,
          );
        },
      ),
    );
  }

  List<DashboardMonthlyComparisonPoint> _monthlyComparisonPoints(
    List<dynamic> salesRows,
    List<dynamic> productionRows,
  ) {
    if (salesRows.isEmpty || productionRows.isEmpty) return [];

    final salesByMonth = <String, double>{};
    for (final row in salesRows) {
      final month = this._normalizeMonthKey(row.month?.toString() ?? '');
      if (month.isEmpty) continue;

      final value = dashboardNumber(row.totalPcs);
      salesByMonth[month] = value.isFinite ? value : 0;
    }

    final productionByMonth = <String, double>{};
    for (final row in productionRows) {
      final month = this._normalizeMonthKey(row.month?.toString() ?? '');
      if (month.isEmpty) continue;

      final value = dashboardNumber(row.totalPcs);
      productionByMonth[month] = value.isFinite ? value : 0;
    }

    final months = {...salesByMonth.keys, ...productionByMonth.keys}.toList()
      ..sort();

    return months.map((month) {
      final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(month);
      final monthNumber = int.tryParse(match?.group(2) ?? '');
      if (match != null &&
          monthNumber != null &&
          monthNumber >= 1 &&
          monthNumber <= 12) {
        final year = match.group(1)!;
        final monthName =
            _DashboardReportSectionsState._monthLabels[monthNumber - 1];
        return DashboardMonthlyComparisonPoint(
          monthKey: month,
          monthLabel: '$monthName $year',
          axisLabel: '$monthName\n${year.substring(2)}',
          salesValue: salesByMonth[month] ?? 0,
          productionValue: productionByMonth[month] ?? 0,
        );
      }

      return DashboardMonthlyComparisonPoint(
        monthKey: month,
        monthLabel: month,
        axisLabel: month,
        salesValue: salesByMonth[month] ?? 0,
        productionValue: productionByMonth[month] ?? 0,
      );
    }).toList();
  }

  String _normalizeMonthKey(String value) {
    final trimmed = value.trim();
    final match = RegExp(r'^(\d{4})[-/](\d{1,2})').firstMatch(trimmed);
    if (match == null) return trimmed;

    final month = int.tryParse(match.group(2) ?? '');
    if (month == null || month < 1 || month > 12) return trimmed;

    return '${match.group(1)}-${month.toString().padLeft(2, '0')}';
  }

  // --------------------------------------------------
  // MAIN BUILD
  // --------------------------------------------------
}
