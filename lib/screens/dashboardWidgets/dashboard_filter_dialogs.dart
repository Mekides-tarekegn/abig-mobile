import 'package:flutter/material.dart';

import '../salesWidgets/sales_report_filters.dart';
import '../productionWidgets/production_report_filters.dart';

class DashboardFilterDialogs {
  static void showGlobalDate({
    required BuildContext context,
    required LayerLink anchorLink,
    required Rect anchorRect,
    required int year,
    required int month,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
      anchorRect,
      'Global Date Filter',
      (dismiss) => SalesReportFilters(
        selectedTab: 0,
        selectedYear: year,
        selectedMonth: month,
        monthFrom: 1,
        monthTo: month,
        maxMonth: maxMonth,
        onApply: (selectedYear, selectedMonth, from, to) {
          onApply([selectedYear, selectedMonth]);
          dismiss();
        },
      ),
    );
  }

  static void showSalesMtd({
    required BuildContext context,
    required LayerLink anchorLink,
    required Rect anchorRect,
    required int year,
    required int month,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
      anchorRect,
      'Sales MTD Filter',
      (dismiss) => SalesReportFilters(
        selectedTab: 0,
        selectedYear: year,
        selectedMonth: month,
        monthFrom: 1,
        monthTo: month,
        maxMonth: maxMonth,
        onApply: (y, m, from, to) {
          onApply([y, m]);
          dismiss();
        },
      ),
    );
  }

  static void showSalesMtdSku({
    required BuildContext context,
    required LayerLink anchorLink,
    required Rect anchorRect,
    required int year,
    required int month,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
      anchorRect,
      'Sales MTD by SKU Filter',
      (dismiss) => SalesReportFilters(
        selectedTab: 0,
        selectedYear: year,
        selectedMonth: month,
        monthFrom: 1,
        monthTo: month,
        maxMonth: maxMonth,
        onApply: (y, m, from, to) {
          onApply([y, m]);
          dismiss();
        },
      ),
    );
  }

  static void showSalesYtd({
    required BuildContext context,
    required LayerLink anchorLink,
    required Rect anchorRect,
    required int year,
    required int monthFrom,
    required int monthTo,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
      anchorRect,
      'Sales YTD Filter',
      (dismiss) => SalesReportFilters(
        selectedTab: 2,
        selectedYear: year,
        selectedMonth: monthTo,
        monthFrom: monthFrom,
        monthTo: monthTo,
        maxMonth: maxMonth,
        onApply: (y, m, from, to) {
          onApply([y, from, to]);
          dismiss();
        },
      ),
    );
  }

  static void showSalesYtdSku({
    required BuildContext context,
    required LayerLink anchorLink,
    required Rect anchorRect,
    required int year,
    required int monthFrom,
    required int monthTo,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
      anchorRect,
      'Sales YTD by SKU Filter',
      (dismiss) => SalesReportFilters(
        selectedTab: 2,
        selectedYear: year,
        selectedMonth: monthTo,
        monthFrom: monthFrom,
        monthTo: monthTo,
        maxMonth: maxMonth,
        onApply: (y, m, from, to) {
          onApply([y, from, to]);
          dismiss();
        },
      ),
    );
  }

  static void showPerformanceYtd({
    required BuildContext context,
    required LayerLink anchorLink,
    required Rect anchorRect,
    required int year,
    required int monthFrom,
    required int monthTo,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
      anchorRect,
      'Performance Filter',
      (dismiss) => SalesReportFilters(
        selectedTab: 2,
        selectedYear: year,
        selectedMonth: monthTo,
        monthFrom: monthFrom,
        monthTo: monthTo,
        maxMonth: maxMonth,
        onApply: (selectedYear, _, selectedMonthFrom, selectedMonthTo) {
          onApply([selectedYear, selectedMonthFrom, selectedMonthTo]);
          dismiss();
        },
      ),
    );
  }

  static void showProductionMtd({
    required BuildContext context,
    required LayerLink anchorLink,
    required Rect anchorRect,
    required String title,
    required int year,
    required int month,
    required ValueChanged<int> onYearChanged,
    required ValueChanged<int> onMonthChanged,
    required VoidCallback onApply,
  }) {
    _show(
      context,
      anchorLink,
      anchorRect,
      title,
      (dismiss) => ProductionReportFilters(
        year: year,
        month: month,
        monthFrom: 1,
        monthTo: month,
        isYtd: false,
        onYearChanged: onYearChanged,
        onMonthChanged: onMonthChanged,
        onMonthFromChanged: (_) {},
        onMonthToChanged: (_) {},
        onApply: () {
          onApply();
          dismiss();
        },
      ),
    );
  }

  static void showProductionYtd({
    required BuildContext context,
    required LayerLink anchorLink,
    required Rect anchorRect,
    required String title,
    required int year,
    required int monthFrom,
    required int monthTo,
    required ValueChanged<int> onYearChanged,
    required ValueChanged<int> onMonthFromChanged,
    required ValueChanged<int> onMonthToChanged,
    required VoidCallback onApply,
  }) {
    _show(
      context,
      anchorLink,
      anchorRect,
      title,
      (dismiss) => ProductionReportFilters(
        year: year,
        month: monthTo,
        monthFrom: monthFrom,
        monthTo: monthTo,
        isYtd: true,
        onYearChanged: onYearChanged,
        onMonthChanged: (_) {},
        onMonthFromChanged: onMonthFromChanged,
        onMonthToChanged: onMonthToChanged,
        onApply: () {
          onApply();
          dismiss();
        },
      ),
    );
  }

  static void _show(
    BuildContext context,
    LayerLink anchorLink,
    Rect anchorRect,
    String title,
    Widget Function(VoidCallback dismiss) buildFilter,
  ) {
    final overlay = Overlay.of(context);
    final mediaQuery = MediaQuery.of(context);
    const edgePadding = 8.0;
    const preferredPopupHeight = 220.0;
    final availableAbove =
        (anchorRect.top - mediaQuery.padding.top - 2 * edgePadding)
            .clamp(0.0, mediaQuery.size.height)
            .toDouble();
    final availableBelow =
        (mediaQuery.size.height -
                mediaQuery.padding.bottom -
                edgePadding -
                anchorRect.bottom -
                edgePadding)
            .clamp(0.0, mediaQuery.size.height)
            .toDouble();
    final showAbove =
        availableBelow < preferredPopupHeight &&
        availableAbove > availableBelow;
    final maxPopupHeight = showAbove ? availableAbove : availableBelow;
    late OverlayEntry entry;
    var dismissed = false;

    void dismiss() {
      if (dismissed) return;
      dismissed = true;
      entry.remove();
      entry.dispose();
    }

    entry = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: dismiss,
              ),
            ),
            CompositedTransformFollower(
              link: anchorLink,
              showWhenUnlinked: false,
              targetAnchor: showAbove
                  ? Alignment.topRight
                  : Alignment.bottomRight,
              followerAnchor: showAbove
                  ? Alignment.bottomRight
                  : Alignment.topRight,
              offset: Offset(0, showAbove ? -edgePadding : edgePadding),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(8),
                color: Theme.of(overlayContext).colorScheme.surface,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxPopupHeight),
                  child: SingleChildScrollView(
                    child: SizedBox(
                      width: 220,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(height: 12),
                            buildFilter(dismiss),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(entry);
  }
}
