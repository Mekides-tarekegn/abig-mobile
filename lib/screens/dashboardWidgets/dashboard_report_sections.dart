import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dashboard_area_chart.dart';
import 'dashboard_report_card.dart';
import 'dashboard_pack_calculator.dart';

import '../salesWidgets/sales_report_widgets.dart';
import '../productionWidgets/production_report_table.dart';

import 'dashboard_helpers.dart';

part 'dashboard_report_sections_core.dart';
part 'dashboard_report_sections_sales.dart';
part 'dashboard_report_sections_production.dart';
part 'dashboard_report_sections_performance.dart';

// ======================================================
// DASHBOARD CHART GROUPS
// ======================================================

enum _DashboardChartGroup { sales, production, performance }

// ======================================================
// DASHBOARD OVERVIEW TABS
// ======================================================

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
                          setState(() {
                            _selectedOverview = index;
                          });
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
      builder: (context, controller, child) {
        return IconButton(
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
        );
      },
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

// ======================================================
// DASHBOARD REPORT VIEW DATA
// ======================================================

class DashboardReportViewData {
  const DashboardReportViewData({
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
  });

  // --------------------------------------------------
  // ASYNC REPORT DATA
  // --------------------------------------------------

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

  // --------------------------------------------------
  // SALES FILTER VALUES
  // --------------------------------------------------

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

  // --------------------------------------------------
  // PRODUCTION FILTER VALUES
  // --------------------------------------------------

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

  // --------------------------------------------------
  // PERFORMANCE FILTER VALUES
  // --------------------------------------------------

  final int performanceYtdYear;
  final int performanceYtdMonthFrom;
  final int performanceYtdMonthTo;

  // --------------------------------------------------
  // FILTER CALLBACKS
  // --------------------------------------------------

  final void Function(LayerLink, Rect) onSalesMtdFilter;
  final void Function(LayerLink, Rect) onSalesMtdSkuFilter;
  final void Function(LayerLink, Rect) onSalesYtdFilter;
  final void Function(LayerLink, Rect) onSalesYtdSkuFilter;

  final void Function(LayerLink, Rect) onProductionMtdFilter;
  final void Function(LayerLink, Rect) onProductionMtdSkuFilter;
  final void Function(LayerLink, Rect) onProductionYtdFilter;
  final void Function(LayerLink, Rect) onProductionYtdSkuFilter;

  final void Function(LayerLink, Rect) onPerformanceFilter;
}

// ======================================================
// DASHBOARD REPORT SECTIONS WIDGET
// ======================================================

class DashboardReportSections extends StatefulWidget {
  const DashboardReportSections({
    super.key,
    required this.chartHeight,
    required this.chartData,
    required this.tableData,

    // Optional legacy data arguments retained for existing callers.
    this.salesMtdOverallSkuAsync,
    this.salesYtdOverallSkuAsync,
    this.productionMtdOverallSkuAsync,
    this.productionYtdOverallSkuAsync,
    this.onSalesYtdDetailMonthSelected,
    this.onProductionYtdDetailMonthSelected,
  });

  final double chartHeight;

  final DashboardReportViewData chartData;
  final DashboardReportViewData tableData;

  // Optional legacy data.
  final AsyncValue<dynamic>? salesYtdOverallSkuAsync;
  final AsyncValue<dynamic>? productionYtdOverallSkuAsync;
  final AsyncValue<dynamic>? salesMtdOverallSkuAsync;
  final AsyncValue<dynamic>? productionMtdOverallSkuAsync;

  final void Function(int year, int month)? onSalesYtdDetailMonthSelected;

  final void Function(int year, int month)? onProductionYtdDetailMonthSelected;

  @override
  State<DashboardReportSections> createState() =>
      _DashboardReportSectionsState();
}

// ======================================================
// DASHBOARD REPORT SECTIONS STATE
// ======================================================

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
          _dashboardOverview()
        else if (_selectedOverview == 1)
          _salesOverview(showDetails: true)
        else if (_selectedOverview == 2)
          _productionOverview(showDetails: true)
        else
          _performanceOverview(showDetails: true),
      ],
    );
  }

  // --------------------------------------------------
  // DASHBOARD OVERVIEW
  // --------------------------------------------------

  Widget _dashboardOverview() {
    final showSales = _selectedDashboardChartGroups.contains(
      _DashboardChartGroup.sales,
    );

    final showProduction = _selectedDashboardChartGroups.contains(
      _DashboardChartGroup.production,
    );

    final showPerformance = _selectedDashboardChartGroups.contains(
      _DashboardChartGroup.performance,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showSales) ...[
          _dashboardSectionHeading(
            'Sales Reports',
            trailing: _dashboardChartSelectionField(),
          ),
          _salesOverview(showDetails: false),
        ],

        if (showProduction) ...[
          _dashboardSectionHeading(
            'Production Reports',
            trailing: showSales ? null : _dashboardChartSelectionField(),
          ),
          _productionOverview(showDetails: false),
        ],

        if (showPerformance) ...[
          _dashboardSectionHeading(
            'Performance Reports',
            trailing: showSales || showProduction
                ? null
                : _dashboardChartSelectionField(),
          ),
          _performanceOverview(showDetails: false),
        ],

        if (!showSales && !showProduction && !showPerformance)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Select a report category to display its charts.',
                    style: TextStyle(color: Color(0xFF777777)),
                  ),
                ),
                _dashboardChartSelectionField(),
              ],
            ),
          ),
      ],
    );
  }

  // --------------------------------------------------
  // REPORT DATA SELECTION
  // --------------------------------------------------

  DashboardReportViewData _reportDataFor(bool showDetails) {
    return showDetails ? widget.tableData : widget.chartData;
  }

  // --------------------------------------------------
  // DASHBOARD CHART CATEGORY SELECTION
  // --------------------------------------------------

  Widget _dashboardChartSelectionField() {
    final allSelected =
        _selectedDashboardChartGroups.length ==
        _DashboardChartGroup.values.length;

    final selectedGroups = _DashboardChartGroup.values
        .where(_selectedDashboardChartGroups.contains)
        .map(_dashboardChartGroupLabel)
        .toList();

    final selectionLabel = allSelected
        ? 'All'
        : selectedGroups.isEmpty
        ? 'Select category'
        : selectedGroups.join(', ');

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          closeOnActivate: false,
          onPressed: () {
            setState(() {
              if (allSelected) {
                _selectedDashboardChartGroups.clear();
              } else {
                _selectedDashboardChartGroups
                  ..clear()
                  ..addAll(_DashboardChartGroup.values);
              }
            });
          },
          child: _dashboardChartMenuItem(title: 'All', selected: allSelected),
        ),

        for (final group in _DashboardChartGroup.values)
          MenuItemButton(
            closeOnActivate: false,
            onPressed: () {
              setState(() {
                if (!_selectedDashboardChartGroups.add(group)) {
                  _selectedDashboardChartGroups.remove(group);
                }
              });
            },
            child: _dashboardChartMenuItem(
              title: _dashboardChartGroupLabel(group),
              selected: _selectedDashboardChartGroups.contains(group),
            ),
          ),
      ],
      builder: (context, controller, child) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: controller.isOpen ? controller.close : controller.open,
            child: Container(
              constraints: const BoxConstraints(minWidth: 130, maxWidth: 175),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFD8E1EA)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.filter_list_rounded,
                    size: 18,
                    color: Color(0xFF1755A5),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      selectionLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF292524),
                      ),
                    ),
                  ),
                  Icon(
                    controller.isOpen
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF777777),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dashboardChartMenuItem({
    required String title,
    required bool selected,
  }) {
    return Row(
      children: [
        Icon(
          selected
              ? Icons.check_box_rounded
              : Icons.check_box_outline_blank_rounded,
          size: 20,
          color: selected ? const Color(0xFF1755A5) : const Color(0xFF777777),
        ),
        const SizedBox(width: 10),
        Text(title),
      ],
    );
  }

  String _dashboardChartGroupLabel(_DashboardChartGroup group) {
    return switch (group) {
      _DashboardChartGroup.sales => 'Sales',
      _DashboardChartGroup.production => 'Production',
      _DashboardChartGroup.performance => 'Performance',
    };
  }

  // --------------------------------------------------
  // SECTION HEADING
  // --------------------------------------------------

  Widget _dashboardSectionHeading(String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0C6904),
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}
