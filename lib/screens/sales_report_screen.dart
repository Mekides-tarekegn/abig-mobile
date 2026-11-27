import 'package:abig/providers/sales_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'salesWidgets/sales_report_filters.dart';
import 'salesWidgets/sales_report_mtd.dart';
import 'salesWidgets/sales_report_mtd_sku.dart';
import 'salesWidgets/sales_report_ytd.dart';

class SalesReportScreen extends ConsumerStatefulWidget {
  const SalesReportScreen({super.key});

  @override
  ConsumerState<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends ConsumerState<SalesReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final LayerLink _filterLayerLink = LayerLink();
  OverlayEntry? _filterOverlay;

  int selectedTab = 0;
  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  int monthFrom = 1;
  int monthTo = DateTime.now().month;

  int get maxMonth {
    return selectedYear == DateTime.now().year ? DateTime.now().month : 12;
  }

  SalesMtdParams get mtdParams {
    return SalesMtdParams(year: selectedYear, month: selectedMonth);
  }

  SalesYtdParams get ytdParams {
    return SalesYtdParams(
      year: selectedYear,
      monthFrom: monthFrom,
      monthTo: monthTo,
    );
  }

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (selectedTab != _tabController.index) {
      setState(() {
        selectedTab = _tabController.index;
      });

      // Refresh the popup content if it is open.
      _filterOverlay?.markNeedsBuild();
    }
  }

  @override
  void dispose() {
    _closeFilters();

    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();

    super.dispose();
  }

  void _onYearChanged(int value) {
    setState(() {
      selectedYear = value;
      selectedMonth = selectedMonth.clamp(1, maxMonth);
      monthFrom = 1;
      monthTo = maxMonth;
    });
  }

  void _onMonthChanged(int value) {
    setState(() {
      selectedMonth = value;
    });
  }

  void _onMonthFromChanged(int value) {
    setState(() {
      monthFrom = value;

      if (monthTo < monthFrom) {
        monthTo = monthFrom;
      }
    });
  }

  void _onMonthToChanged(int value) {
    setState(() {
      monthTo = value;
    });
  }

  void _closeFilters() {
    _filterOverlay?.remove();
    _filterOverlay?.dispose();
    _filterOverlay = null;
  }

  void _showFilters() {
    if (_filterOverlay != null) {
      _closeFilters();
      return;
    }

    final overlay = Overlay.of(context);

    _filterOverlay = OverlayEntry(
      builder: (overlayContext) {
        final screenWidth = MediaQuery.sizeOf(overlayContext).width;
        final popupWidth = (screenWidth * 0.5).clamp(140.0, 170.0).toDouble();
        return Stack(
          children: [
            // Tap outside the popup to close it.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeFilters,
                child: const SizedBox.expand(),
              ),
            ),

            // Keep the popup attached to the filter icon.
            CompositedTransformFollower(
              link: _filterLayerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: const Offset(0, 8),
              child: Material(
                elevation: 12,
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: popupWidth,
                  child: SalesReportFilters(
                    selectedTab: selectedTab,
                    selectedYear: selectedYear,
                    selectedMonth: selectedMonth,
                    monthFrom: monthFrom,
                    monthTo: monthTo,
                    maxMonth: maxMonth,
                    onApply: (year, month, from, to) {
                      setState(() {
                        selectedYear = year;
                        selectedMonth = month;
                        monthFrom = from;
                        monthTo = to;
                      });

                      _closeFilters();
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(_filterOverlay!);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sales Reports',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          CompositedTransformTarget(
            link: _filterLayerLink,
            child: IconButton(
              tooltip: 'Report filters',
              onPressed: _showFilters,
              icon: const Icon(Icons.filter_list),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(42),
          child: Container(
            height: 38,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF008000),
              borderRadius: BorderRadius.circular(5),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              indicatorColor: Colors.white,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white,
              labelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'MTD'),
                Tab(text: 'MTD by SKU'),
                Tab(text: 'YTD'),
                Tab(text: 'YTD by SKU'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          MtdSalesReport(
            params: mtdParams,
            selectedMonth: selectedMonth,
            selectedYear: selectedYear,
          ),
          MtdSkuReport(params: mtdParams, selectedMonth: selectedMonth),
          YtdSalesReport(
            params: ytdParams,
            monthFrom: monthFrom,
            monthTo: monthTo,
          ),
          YtdSkuReport(
            params: ytdParams,
            monthFrom: monthFrom,
            monthTo: monthTo,
          ),
        ],
      ),
    );
  }
}
