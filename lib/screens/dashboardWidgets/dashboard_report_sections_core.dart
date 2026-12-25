part of 'dashboard_report_sections.dart';

extension _DashboardReportSectionsCore on _DashboardReportSectionsState {
  // --------------------------------------------------
  // NO-DATA PERIOD FORMATTING
  // --------------------------------------------------

  String _mtdNoDataPeriod(int year, int month) {
    if (year <= 0 || month < 1 || month > 12) {
      return 'the selected month';
    }

    final monthName = _DashboardReportSectionsState._monthLabels[month - 1]
        .toLowerCase();

    return '$monthName-$year';
  }

  String _ytdNoDataPeriod(int year, int monthFrom, int monthTo) {
    if (year <= 0 || monthFrom < 1 || monthTo > 12 || monthFrom > monthTo) {
      return 'the selected period';
    }

    final from = _DashboardReportSectionsState._monthLabels[monthFrom - 1]
        .toLowerCase();

    final to = _DashboardReportSectionsState._monthLabels[monthTo - 1]
        .toLowerCase();

    return '$from–$to $year';
  }

  // --------------------------------------------------
  // DATE RANGE FORMATTING
  // --------------------------------------------------

  String? _mtdDateRange({
    required String? dateFrom,
    required String? dateTo,
    required int year,
    required int month,
    String? dataAsOf,
  }) {
    final from = dateFrom?.trim();
    final to = dateTo?.trim();

    if (from != null && from.isNotEmpty && to != null && to.isNotEmpty) {
      return '${_formatDateValue(from)} – ${_formatDateValue(to)}';
    }

    if (year <= 0 || month < 1 || month > 12) {
      return null;
    }

    final start = DateTime(year, month, 1);
    var end = DateTime(year, month + 1, 0);

    final asOf = DateTime.tryParse(dataAsOf?.trim() ?? '');

    if (asOf != null && !asOf.isBefore(start) && asOf.isBefore(end)) {
      end = asOf;
    }

    return '${_formatDate(start)} – ${_formatDate(end)}';
  }

  String? _ytdDateRange({
    required int year,
    required int monthFrom,
    required int monthTo,
    String? dataAsOf,
  }) {
    if (year <= 0 || monthFrom < 1 || monthTo > 12 || monthFrom > monthTo) {
      return null;
    }

    final start = DateTime(year, monthFrom, 1);
    var end = DateTime(year, monthTo + 1, 0);

    // Safe parsing: dataAsOf may be null or empty.
    final asOf = DateTime.tryParse(dataAsOf?.trim() ?? '');

    if (asOf != null && !asOf.isBefore(start) && asOf.isBefore(end)) {
      end = asOf;
    }

    return '${_formatDate(start)} – ${_formatDate(end)}';
  }

  String _formatDateValue(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : _formatDate(date);
  }

  String _formatDate(DateTime date) {
    return '${_DashboardReportSectionsState._monthLabels[date.month - 1]} '
        '${date.day}, ${date.year}';
  }

  // --------------------------------------------------
  // COMMON REPORT CARD
  // --------------------------------------------------

  Widget _reportCard({
    required String title,
    required String subtitle,
    required String noDataPeriod,
    required AsyncValue<dynamic> async,
    required List<dynamic> Function(dynamic report) getRows,
    required Widget Function(dynamic report, Widget filter, double bottomMargin)
    buildCard,
    required void Function(LayerLink, Rect) onFilter,
    required bool showDetails,
    bool isLast = false,
  }) {
    final filter = DashboardFilterIcon(onTap: onFilter);
    final bottomMargin = isLast ? 4.0 : 14.0;

    final noDataMessage =
        'No data available for $noDataPeriod. '
        'Please select another date range.';

    return async.when(
      // Loading
      loading: () => DashboardReportCard(
        title: title,
        subtitle: subtitle,
        filter: filter,
        bottomMargin: bottomMargin,
        showDetails: showDetails,
        chart: const DashboardEmptyState(isLoading: true),
        details: const DashboardEmptyState(isLoading: true),
      ),

      // API error
      error: (error, stack) => DashboardReportCard(
        title: title,
        subtitle: subtitle,
        filter: filter,
        bottomMargin: bottomMargin,
        showDetails: showDetails,
        chart: DashboardEmptyState(message: noDataMessage),
        details: DashboardEmptyState(message: noDataMessage),
      ),

      // Successful API response
      data: (report) {
        final rows = getRows(report);

        // Empty data
        if (rows.isEmpty) {
          return DashboardReportCard(
            title: title,
            subtitle: subtitle,
            filter: filter,
            bottomMargin: bottomMargin,
            showDetails: showDetails,
            chart: DashboardEmptyState(message: noDataMessage),
            details: DashboardEmptyState(message: noDataMessage),
          );
        }

        // Data available
        return buildCard(report, filter, bottomMargin);
      },
    );
  }
}
