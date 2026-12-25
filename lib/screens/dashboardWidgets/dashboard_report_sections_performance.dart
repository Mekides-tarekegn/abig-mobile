part of 'dashboard_report_sections.dart';

extension _DashboardReportSectionsPerformance on _DashboardReportSectionsState {
  // --------------------------------------------------
  // PERFORMANCE PLACEHOLDER
  // --------------------------------------------------

  Widget _performancePlaceholder({
    required String message,
    required bool showDetails,
    bool isLoading = false,
  }) {
    final data = _reportDataFor(showDetails);

    final emptyState = DashboardEmptyState(
      message: message,
      isLoading: isLoading,
    );

    return DashboardReportCard(
      title: 'Monthly Performance',
      subtitle: 'Sales vs. production by month',
      filter: DashboardFilterIcon(onTap: data.onPerformanceFilter),
      chart: emptyState,
      details: emptyState,
      showDetails: showDetails,
      bottomMargin: 4,
    );
  }

  // --------------------------------------------------
  // PERFORMANCE OVERVIEW
  // --------------------------------------------------

  Widget _performanceOverview({required bool showDetails}) {
    final data = _reportDataFor(showDetails);

    return data.performanceSalesYtdAsync.when(
      loading: () => _performancePlaceholder(
        message: 'Loading monthly performance...',
        showDetails: showDetails,
        isLoading: true,
      ),
      error: (error, stackTrace) => _performancePlaceholder(
        message:
            'No data available in this date range. '
            'Please select another date range.',
        showDetails: showDetails,
      ),
      data: (salesReport) {
        return data.performanceProductionYtdAsync.when(
          loading: () => _performancePlaceholder(
            message: 'Loading monthly performance...',
            showDetails: showDetails,
            isLoading: true,
          ),
          error: (error, stackTrace) => _performancePlaceholder(
            message:
                'No data available in this date range. '
                'Please select another date range.',
            showDetails: showDetails,
          ),
          data: (productionReport) {
            final points = _monthlyComparisonPoints(
              salesReport.rows,
              productionReport.rows,
            );

            if (points.isEmpty) {
              return _performancePlaceholder(
                message:
                    'No data available in this date range. '
                    'Please select another date range.',
                showDetails: showDetails,
              );
            }

            return DashboardReportCard(
              title: 'Monthly Performance',
              subtitle: 'Sales vs. production by month',
              dateRange: _ytdDateRange(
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
        );
      },
    );
  }

  // --------------------------------------------------
  // MONTHLY COMPARISON POINTS
  // --------------------------------------------------

  List<DashboardMonthlyComparisonPoint> _monthlyComparisonPoints(
    List<dynamic> salesRows,
    List<dynamic> productionRows,
  ) {
    final salesByMonth = <String, double>{};

    for (final row in salesRows) {
      final month = _normalizeMonthKey(row.month?.toString() ?? '');

      if (month.isEmpty) continue;

      final value = dashboardNumber(row.totalPacks);

      salesByMonth[month] = value.isFinite ? value : 0;
    }

    final productionByMonth = <String, double>{};

    for (final row in productionRows) {
      final month = _normalizeMonthKey(row.month?.toString() ?? '');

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

  // --------------------------------------------------
  // NORMALIZE MONTH KEY
  // --------------------------------------------------

  String _normalizeMonthKey(String value) {
    final trimmed = value.trim();

    final match = RegExp(r'^(\d{4})[-/](\d{1,2})').firstMatch(trimmed);

    if (match == null) return trimmed;

    final month = int.tryParse(match.group(2) ?? '');

    if (month == null || month < 1 || month > 12) {
      return trimmed;
    }

    return '${match.group(1)}-${month.toString().padLeft(2, '0')}';
  }
}
