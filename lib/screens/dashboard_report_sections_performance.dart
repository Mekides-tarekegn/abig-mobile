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

    final filter = DashboardFilterIcon(onTap: widget.onPerformanceFilter);

    return DashboardReportCard(
      title: 'Monthly Performance',
      subtitle: 'Sales vs. production by month',
      filter: filter,
      chart: emptyState,
      details: emptyState,
      bottomMargin: 4,
    );
  }

  Widget _performanceOverview() {
    return widget.performanceSalesYtdAsync.when(
      loading: () => this._performancePlaceholder(
        message: 'Loading monthly performance...',
        isLoading: true,
      ),
      error: (error, stack) => this._performanceFallback(
        message: 'Unable to load monthly sales data.',
        onRetry: widget.onRetryPerformanceSalesYtd,
      ),
      data: (salesReport) => widget.performanceProductionYtdAsync.when(
        loading: () => this._performancePlaceholder(
          message: 'Loading monthly performance...',
          isLoading: true,
        ),
        error: (error, stack) => this._performanceFallback(
          message: 'Unable to load monthly production data.',
          onRetry: widget.onRetryPerformanceProductionYtd,
        ),
        data: (productionReport) {
          final points = this._monthlyComparisonPoints(
            salesReport.rows,
            productionReport.rows,
          );
          if (points.isEmpty) {
            return this._performanceFallback(
              message: 'No data found for this range.',
              onRetry: () {
                widget.onRetryPerformanceSalesYtd();
                widget.onRetryPerformanceProductionYtd();
              },
            );
          }

          return DashboardReportCard(
            title: 'Monthly Performance',
            subtitle: 'Sales vs. production by month',
            dateRange: this._ytdDateRange(
              year: salesReport.year,
              monthFrom: salesReport.monthFrom,
              monthTo: salesReport.monthTo,
              dataAsOf: salesReport.dataAsOf,
            ),
            filter: DashboardFilterIcon(onTap: widget.onPerformanceFilter),
            chart: DashboardMonthlyComparisonChart(points: points),
            details: DashboardMonthlyComparisonTable(points: points),
            bottomMargin: 4,
          );
        },
      ),
    );
  }

  Widget _performanceFallback({
    required String message,
    required VoidCallback onRetry,
  }) {
    final exhausted =
        widget.fallback.attempts('performanceYtd') >=
        DashboardFallbackTracker.maxAttempts;

    if (!exhausted) {
      this._scheduleFallback(
        key: 'performanceYtd',
        year: widget.performanceYtdYear,
        month: widget.performanceYtdMonthTo,
        monthFrom: widget.performanceYtdMonthFrom,
        isYtd: true,
      );
    }

    return this._performancePlaceholder(
      message: exhausted
          ? message
          : 'No data for this range. Checking previous periods...',
      onRetry: exhausted ? onRetry : null,
    );
  }

  List<DashboardMonthlyComparisonPoint> _monthlyComparisonPoints(
    List<dynamic> salesRows,
    List<dynamic> productionRows,
  ) {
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
