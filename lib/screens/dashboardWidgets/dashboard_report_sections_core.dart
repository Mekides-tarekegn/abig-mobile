part of 'dashboard_report_sections.dart';

enum _DashboardChartGroup { sales, production, performance }

mixin _DashboardReportSectionsTabs on State<DashboardReportSections> {
  int _selectedOverview = 0;
  final Set<int> _visibleOverviewTabs = {0, 1, 2};
  final Set<_DashboardChartGroup> _selectedDashboardChartGroups = {
    _DashboardChartGroup.sales,
    _DashboardChartGroup.production,
    _DashboardChartGroup.performance,
  };

  Widget _overviewTab({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected
                  ? const Color.fromARGB(255, 12, 105, 4)
                  : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected
                  ? const Color.fromARGB(255, 12, 105, 4)
                  : Colors.black54,
            ),
            const SizedBox(width: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected
                    ? const Color.fromARGB(255, 12, 105, 4)
                    : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewTabs() {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final index in _visibleOverviewTabs.toList()..sort())
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: _overviewTab(
                        title: _overviewTabTitle(index),
                        icon: _overviewTabIcon(index),
                        selected: _selectedOverview == index,
                        onTap: () {
                          setState(() => _selectedOverview = index);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          _overviewTabMenu(),
        ],
      ),
    );
  }

  Widget _overviewTabMenu() {
    const titles = ['Dashboard', 'Sales', 'Production', 'Performance'];
    const icons = [
      Icons.dashboard_outlined,
      Icons.trending_up,
      Icons.factory_outlined,
      Icons.bar_chart_rounded,
    ];

    return MenuAnchor(
      menuChildren: [
        for (var index = 0; index < titles.length; index++)
          MenuItemButton(
            closeOnActivate: false,
            onPressed:
                _visibleOverviewTabs.contains(index) &&
                    _visibleOverviewTabs.length == 1
                ? null
                : () {
                    setState(() {
                      if (!_visibleOverviewTabs.add(index)) {
                        _visibleOverviewTabs.remove(index);
                        if (_selectedOverview == index) {
                          _selectedOverview = _visibleOverviewTabs.isEmpty
                              ? 0
                              : _visibleOverviewTabs.first;
                        }
                      }
                    });
                  },
            child: Row(
              children: [
                Icon(
                  _visibleOverviewTabs.contains(index)
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 20,
                  color: _visibleOverviewTabs.contains(index)
                      ? const Color(0xFF1755A5)
                      : const Color(0xFF777777),
                ),
                const SizedBox(width: 8),
                Icon(icons[index], size: 18),
                const SizedBox(width: 8),
                Text(titles[index]),
              ],
            ),
          ),
      ],
      builder: (context, controller, child) => IconButton(
        tooltip: 'Choose visible tabs',
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        padding: EdgeInsets.zero,
        onPressed: controller.isOpen ? controller.close : controller.open,
        icon: Icon(
          controller.isOpen
              ? Icons.arrow_drop_up_rounded
              : Icons.arrow_drop_down_rounded,
          size: 26,
          color: const Color(0xFF555555),
        ),
      ),
    );
  }

  String _overviewTabTitle(int index) {
    return const ['Dashboard', 'Sales', 'Production', 'Performance'][index];
  }

  IconData _overviewTabIcon(int index) {
    return const [
      Icons.dashboard_outlined,
      Icons.trending_up,
      Icons.factory_outlined,
      Icons.bar_chart_rounded,
    ][index];
  }
}

extension _DashboardReportSectionsCore on _DashboardReportSectionsState {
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
      final toDate = DateTime.tryParse(to);
      final cappedTo = toDate == null ? null : _capToLastDataDate(toDate);
      return '${_formatDateValue(from)} – ${cappedTo == null ? to : _formatDate(cappedTo)}';
    }

    if (year <= 0 || month < 1 || month > 12) return null;

    final start = DateTime(year, month, 1);
    var end = DateTime(year, month + 1, 0);
    final asOf = DateTime.tryParse(dataAsOf?.trim() ?? '');
    if (asOf != null && !asOf.isBefore(start) && asOf.isBefore(end)) {
      end = asOf;
    }
    end = _capToLastDataDate(end);
    return '${_formatDate(start)} – ${_formatDate(end)}';
  }

  String? _ytdDateRange({
    required int year,
    required int monthFrom,
    required int monthTo,
    required String? dataAsOf,
  }) {
    if (year <= 0 || monthFrom < 1 || monthTo > 12 || monthFrom > monthTo) {
      return null;
    }

    final start = DateTime(year, monthFrom, 1);
    var end = DateTime(year, monthTo + 1, 0);
    final asOf = DateTime.tryParse(dataAsOf?.trim() ?? '');
    if (asOf != null && !asOf.isBefore(start) && asOf.isBefore(end)) {
      end = asOf;
    }
    end = _capToLastDataDate(end);
    return '${_formatDate(start)} – ${_formatDate(end)}';
  }

  DateTime _capToLastDataDate(DateTime date) {
    return date.isAfter(dashboardLastDataDate) ? dashboardLastDataDate : date;
  }

  String _formatDateValue(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : _formatDate(date);
  }

  String _formatDate(DateTime date) {
    return '${_DashboardReportSectionsState._monthLabels[date.month - 1]} ${date.day}, ${date.year}';
  }

  // --------------------------------------------------
  // AUTOMATIC FALLBACK
  // --------------------------------------------------

  void _scheduleFallback({
    required String key,
    required int year,
    required int month,
    required int monthFrom,
    required bool isYtd,
    required void Function(String key, int year, int month) onFallbackDate,
  }) {
    if (!widget.fallback.begin(key)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        widget.fallback.finish(key);
        return;
      }

      final nextDate = widget.fallback.previousDate(
        key: key,
        year: year,
        month: month,
        isYtd: isYtd,
        monthFrom: monthFrom,
      );

      if (nextDate != null) {
        onFallbackDate(key, nextDate.year, nextDate.month);
      }

      widget.fallback.finish(key);
    });
  }

  // --------------------------------------------------
  // COMMON REPORT CARD
  // --------------------------------------------------

  Widget _reportCard({
    required String key,
    required String title,
    required String subtitle,
    required AsyncValue<dynamic> async,
    required List<dynamic> Function(dynamic report) getRows,
    required Widget Function(dynamic report, Widget filter, double bottomMargin)
    buildCard,
    required void Function(LayerLink, Rect) onFilter,
    required VoidCallback onRetry,
    required void Function(String key, int year, int month) onFallbackDate,
    required int year,
    required int month,
    required int monthFrom,
    required bool isYtd,
    required bool showDetails,
    bool isLast = false,
  }) {
    final filter = DashboardFilterIcon(onTap: onFilter);
    final bottomMargin = isLast ? 4.0 : 14.0;

    return async.when(
      loading: () => DashboardReportCard(
        title: title,
        subtitle: subtitle,
        filter: filter,
        bottomMargin: bottomMargin,
        showDetails: showDetails,
        chart: const DashboardEmptyState(isLoading: true),
        details: const DashboardEmptyState(
          message: 'Report details are loading.',
          isLoading: true,
        ),
      ),
      error: (error, stack) {
        final exhausted =
            widget.fallback.attempts(key) >=
            DashboardFallbackTracker.maxAttempts;

        if (!exhausted) {
          _scheduleFallback(
            key: key,
            year: year,
            month: month,
            monthFrom: monthFrom,
            isYtd: isYtd,
            onFallbackDate: onFallbackDate,
          );
        }

        return DashboardReportCard(
          title: title,
          subtitle: subtitle,
          filter: filter,
          bottomMargin: bottomMargin,
          showDetails: showDetails,
          chart: DashboardEmptyState(
            message: exhausted
                ? 'No data found in the previous 12 periods.'
                : 'Searching previous periods for available data...',
            onRetry: exhausted ? onRetry : null,
          ),
          details: DashboardEmptyState(
            message: exhausted
                ? 'No report details are available.'
                : 'Searching previous periods for report details...',
            onRetry: exhausted ? onRetry : null,
          ),
        );
      },
      data: (report) {
        final rows = getRows(report);

        if (rows.isEmpty) {
          final exhausted =
              widget.fallback.attempts(key) >=
              DashboardFallbackTracker.maxAttempts;

          if (!exhausted) {
            _scheduleFallback(
              key: key,
              year: year,
              month: month,
              monthFrom: monthFrom,
              isYtd: isYtd,
              onFallbackDate: onFallbackDate,
            );
          }

          return DashboardReportCard(
            title: title,
            subtitle: subtitle,
            filter: filter,
            bottomMargin: bottomMargin,
            showDetails: showDetails,
            chart: DashboardEmptyState(
              message: exhausted
                  ? 'No data found in the previous 12 periods.'
                  : 'No data for this period. Checking previous periods...',
              onRetry: exhausted ? onRetry : null,
            ),
            details: DashboardEmptyState(
              message: exhausted
                  ? 'No report details are available.'
                  : 'Checking previous periods...',
              onRetry: exhausted ? onRetry : null,
            ),
          );
        }

        widget.fallback.reset(key);

        return buildCard(report, filter, bottomMargin);
      },
    );
  }

  // --------------------------------------------------
  // SALES OVERVIEW
  // --------------------------------------------------
}
