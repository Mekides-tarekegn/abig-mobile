part of 'dashboard_report_sections.dart';

extension _DashboardReportSectionsPerformance on _DashboardReportSectionsState {
  Widget _performancePlaceholder({
    required String message,
    required bool showDetails,
    bool isLoading = false,
    VoidCallback? onRetry,
  }) {
    final data = _reportDataFor(showDetails);
    final emptyState = DashboardEmptyState(
      message: message,
      isLoading: isLoading,
      onRetry: onRetry,
    );

    final filter = DashboardFilterIcon(onTap: data.onPerformanceFilter);

    return DashboardReportCard(
      title: 'Monthly Performance',
      subtitle: 'Sales vs. production by month',
      filter: filter,
      chart: emptyState,
      details: emptyState,
      showDetails: showDetails,
      bottomMargin: 4,
    );
  }

  Widget _performanceOverview({required bool showDetails}) {
    final data = _reportDataFor(showDetails);

    return data.performanceSalesYtdAsync.when(
      loading: () => this._performancePlaceholder(
        message: 'Loading monthly performance...',
        showDetails: showDetails,
        isLoading: true,
      ),
      error: (error, stack) => this._performanceFallback(
        message: 'Unable to load monthly sales data.',
        onRetry: data.onRetryPerformanceSalesYtd,
        showDetails: showDetails,
      ),
      data: (salesReport) => data.performanceProductionYtdAsync.when(
        loading: () => this._performancePlaceholder(
          message: 'Loading monthly performance...',
          showDetails: showDetails,
          isLoading: true,
        ),
        error: (error, stack) => this._performanceFallback(
          message: 'Unable to load monthly production data.',
          onRetry: data.onRetryPerformanceProductionYtd,
          showDetails: showDetails,
        ),
        data: (productionReport) {
          final points = this._monthlyComparisonPoints(
            salesReport.rows,
            productionReport.rows,
          );
          if (points.isEmpty) {
            return this._performanceFallback(
              message: 'No data found for this range.',
              showDetails: showDetails,
              onRetry: () {
                data.onRetryPerformanceSalesYtd();
                data.onRetryPerformanceProductionYtd();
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
            filter: DashboardFilterIcon(onTap: data.onPerformanceFilter),
            chart: DashboardMonthlyComparisonChart(points: points),
            details: DashboardMonthlyComparisonTable(points: points),
            showDetails: showDetails,
            bottomMargin: 4,
          );
        },
      ),
    );
  }

  Widget _performanceFallback({
    required String message,
    required VoidCallback onRetry,
    required bool showDetails,
  }) {
    final data = _reportDataFor(showDetails);
    final key = showDetails ? 'performanceYtd' : 'performanceYtdChart';
    final exhausted =
        widget.fallback.attempts(key) >= DashboardFallbackTracker.maxAttempts;

    if (!exhausted) {
      this._scheduleFallback(
        key: key,
        year: data.performanceYtdYear,
        month: data.performanceYtdMonthTo,
        monthFrom: data.performanceYtdMonthFrom,
        isYtd: true,
        onFallbackDate: data.onFallbackDate,
      );
    }

    return this._performancePlaceholder(
      message: exhausted
          ? message
          : 'No data for this range. Checking previous periods...',
      showDetails: showDetails,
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

      final value = dashboardNumber(row.totalPacks);
      salesByMonth[month] = value.isFinite ? value : 0;
    }

    final productionByMonth = <String, double>{};
    for (final row in productionRows) {
      final month = this._normalizeMonthKey(row.month?.toString() ?? '');
      if (month.isEmpty) continue;

      final value = dashboardNumber(row.totalPacks);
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
