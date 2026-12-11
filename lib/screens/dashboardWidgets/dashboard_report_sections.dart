import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dashboard_area_chart.dart';
import 'dashboard_report_card.dart';
import 'dashboard_pack_calculator.dart';

import '../salesWidgets/sales_report_widgets.dart';
import '../productionWidgets/production_report_table.dart';

import 'dashboard_fallback.dart';
import 'dashboard_helpers.dart';
part 'dashboard_report_sections_core.dart';
part 'dashboard_report_sections_sales.dart';
part 'dashboard_report_sections_production.dart';
part 'dashboard_report_sections_performance.dart';

class DashboardReportSections extends StatefulWidget {
  const DashboardReportSections({
    super.key,
    required this.fallback,
    required this.chartHeight,
    required this.salesMtdAsync,
    required this.salesMtdSkuAsync,
    required this.salesYtdAsync,
    required this.salesYtdSkuAsync,
    required this.performanceSalesYtdAsync,
    required this.productionMtdAsync,
    required this.productionMtdSkuAsync,
    required this.productionYtdAsync,
    required this.productionYtdSkuAsync,
    required this.performanceProductionYtdAsync,
    required this.salesMtdYear,
    required this.salesMtdMonth,
    required this.salesMtdSkuYear,
    required this.salesMtdSkuMonth,
    required this.salesYtdYear,
    required this.salesYtdMonthFrom,
    required this.salesYtdMonthTo,
    required this.salesYtdSkuYear,
    required this.salesYtdSkuMonthFrom,
    required this.salesYtdSkuMonthTo,
    required this.productionMtdYear,
    required this.productionMtdMonth,
    required this.productionMtdSkuYear,
    required this.productionMtdSkuMonth,
    required this.productionYtdYear,
    required this.productionYtdMonthFrom,
    required this.productionYtdMonthTo,
    required this.productionYtdSkuYear,
    required this.productionYtdSkuMonthFrom,
    required this.productionYtdSkuMonthTo,
    required this.performanceYtdYear,
    required this.performanceYtdMonthFrom,
    required this.performanceYtdMonthTo,
    required this.onSalesMtdFilter,
    required this.onSalesMtdSkuFilter,
    required this.onSalesYtdFilter,
    required this.onSalesYtdSkuFilter,
    required this.onProductionMtdFilter,
    required this.onProductionMtdSkuFilter,
    required this.onProductionYtdFilter,
    required this.onProductionYtdSkuFilter,
    required this.onPerformanceFilter,
    required this.onFallbackDate,
    required this.onRetrySalesMtd,
    required this.onRetrySalesMtdSku,
    required this.onRetrySalesYtd,
    required this.onRetrySalesYtdSku,
    required this.onRetryProductionMtd,
    required this.onRetryProductionMtdSku,
    required this.onRetryProductionYtd,
    required this.onRetryProductionYtdSku,
    required this.onRetryPerformanceSalesYtd,
    required this.onRetryPerformanceProductionYtd,
    // Optional legacy arguments accepted for existing callers. The expandable
    // SKU-breakdown feature has been removed and these values are unused.
    this.salesMtdOverallSkuAsync,
    this.salesYtdOverallSkuAsync,
    this.productionMtdOverallSkuAsync,
    this.productionYtdOverallSkuAsync,
    this.onSalesYtdDetailMonthSelected,
    this.onProductionYtdDetailMonthSelected,
    VoidCallback? onRetrySalesMtdOverallSkuDetails,
    VoidCallback? onRetrySalesYtdOverallSkuDetails,
    VoidCallback? onRetryProductionMtdOverallSkuDetails,
    VoidCallback? onRetryProductionYtdOverallSkuDetails,
  });

  final DashboardFallbackTracker fallback;
  final double chartHeight;

  final AsyncValue<dynamic> salesMtdAsync;
  final AsyncValue<dynamic> salesMtdSkuAsync;
  final AsyncValue<dynamic> salesYtdAsync;
  final AsyncValue<dynamic> salesYtdSkuAsync;
  final AsyncValue<dynamic> performanceSalesYtdAsync;

  final AsyncValue<dynamic> productionMtdAsync;
  final AsyncValue<dynamic> productionMtdSkuAsync;
  final AsyncValue<dynamic> productionYtdAsync;
  final AsyncValue<dynamic> productionYtdSkuAsync;
  final AsyncValue<dynamic> performanceProductionYtdAsync;

  final AsyncValue<dynamic>? salesYtdOverallSkuAsync;
  final AsyncValue<dynamic>? productionYtdOverallSkuAsync;
  final AsyncValue<dynamic>? salesMtdOverallSkuAsync;
  final AsyncValue<dynamic>? productionMtdOverallSkuAsync;

  final int salesMtdYear;
  final int salesMtdMonth;
  final int salesMtdSkuYear;
  final int salesMtdSkuMonth;

  final int salesYtdYear;
  final int salesYtdMonthFrom;
  final int salesYtdMonthTo;

  final int salesYtdSkuYear;
  final int salesYtdSkuMonthFrom;
  final int salesYtdSkuMonthTo;

  final int productionMtdYear;
  final int productionMtdMonth;
  final int productionMtdSkuYear;
  final int productionMtdSkuMonth;

  final int productionYtdYear;
  final int productionYtdMonthFrom;
  final int productionYtdMonthTo;

  final int productionYtdSkuYear;
  final int productionYtdSkuMonthFrom;
  final int productionYtdSkuMonthTo;

  final int performanceYtdYear;
  final int performanceYtdMonthFrom;
  final int performanceYtdMonthTo;

  final void Function(LayerLink, Rect) onSalesMtdFilter;
  final void Function(LayerLink, Rect) onSalesMtdSkuFilter;
  final void Function(LayerLink, Rect) onSalesYtdFilter;
  final void Function(LayerLink, Rect) onSalesYtdSkuFilter;

  final void Function(LayerLink, Rect) onProductionMtdFilter;
  final void Function(LayerLink, Rect) onProductionMtdSkuFilter;
  final void Function(LayerLink, Rect) onProductionYtdFilter;
  final void Function(LayerLink, Rect) onProductionYtdSkuFilter;
  final void Function(LayerLink, Rect) onPerformanceFilter;

  final void Function(String key, int year, int month) onFallbackDate;

  final VoidCallback onRetrySalesMtd;
  final VoidCallback onRetrySalesMtdSku;
  final VoidCallback onRetrySalesYtd;
  final VoidCallback onRetrySalesYtdSku;

  final VoidCallback onRetryProductionMtd;
  final VoidCallback onRetryProductionMtdSku;
  final VoidCallback onRetryProductionYtd;
  final VoidCallback onRetryProductionYtdSku;
  final VoidCallback onRetryPerformanceSalesYtd;
  final VoidCallback onRetryPerformanceProductionYtd;

  final void Function(int year, int month)? onSalesYtdDetailMonthSelected;
  final void Function(int year, int month)? onProductionYtdDetailMonthSelected;

  @override
  State<DashboardReportSections> createState() =>
      _DashboardReportSectionsState();
}

class _DashboardReportSectionsState extends State<DashboardReportSections>
    with _DashboardReportSectionsTabs {
  static const _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _overviewTabs(),

        if (_selectedOverview == 0)
          _salesOverview()
        else if (_selectedOverview == 1)
          _productionOverview()
        else
          _performanceOverview(),
      ],
    );
  }
}
