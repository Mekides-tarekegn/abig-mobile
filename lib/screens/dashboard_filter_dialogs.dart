import 'package:flutter/material.dart';

import 'salesWidgets/sales_report_filters.dart';
import 'productionWidgets/production_report_filters.dart';

class DashboardFilterDialogs {
  static void showSalesMtd({
    required BuildContext context,
    required LayerLink anchorLink,
    required int year,
    required int month,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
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
    required int year,
    required int month,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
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
    required int year,
    required int monthFrom,
    required int monthTo,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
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
    required int year,
    required int monthFrom,
    required int monthTo,
    required int maxMonth,
    required ValueChanged<List<int>> onApply,
  }) {
    _show(
      context,
      anchorLink,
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

  static void showProductionMtd({
    required BuildContext context,
    required LayerLink anchorLink,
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
    String title,
    Widget Function(VoidCallback dismiss) buildFilter,
  ) {
    final overlay = Overlay.of(context);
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
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: const Offset(0, 8),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(8),
                color: Theme.of(overlayContext).colorScheme.surface,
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
          ],
        );
      },
    );

    overlay.insert(entry);
  }
}
