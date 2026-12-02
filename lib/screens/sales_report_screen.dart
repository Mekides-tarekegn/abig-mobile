import 'package:abig/providers/auth_provider.dart';
import 'package:abig/providers/sales_providers.dart';
import 'package:abig/screens/dashboardWidgets/connection_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'change_password_screen.dart';
import 'dashboard_drawer.dart';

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

  // CLOSE FILTER POPUP

  void _closeFilters() {
    _filterOverlay?.remove();
    _filterOverlay?.dispose();
    _filterOverlay = null;
  }

  // SHOW FILTER POPUP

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
            // TAP OUTSIDE TO CLOSE

            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeFilters,
                child: const SizedBox.expand(),
              ),
            ),

            // FILTER POPUP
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

  String get filterDateRange {
    final startDate = DateTime(
      selectedYear,
      selectedTab < 2 ? selectedMonth : monthFrom,
      1,
    );

    final endDate = DateTime(
      selectedYear,
      selectedTab < 2 ? selectedMonth + 1 : monthTo + 1,
      0,
    );

    String formatDate(DateTime date) {
      const months = [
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

      return '${date.day.toString().padLeft(2, '0')}-'
          '${months[date.month - 1]}-${date.year}';
    }

    return '${formatDate(startDate)} to ${formatDate(endDate)}';
  }
  // SIDEBAR NAVIGATION

  void _openDashboard() {
    // Close drawer
    Navigator.pop(context);

    // Return to the dashboard
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _openSalesReports() {
    // Already on Sales Reports; close drawer only
    Navigator.pop(context);
  }

  void _openProductionReports() {
    // Close drawer
    Navigator.pop(context);

    // Navigate to Production Reports
    Navigator.pushNamed(context, '/production-reports');
  }

  // BUILD SCREEN

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.value;

    final companyName = user?.companyCode ?? 'ASKU';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      // LEFT SIDEBAR
      drawer: DashboardDrawer(
        companyName: companyName,

        onDashboardTap: _openDashboard,

        onSalesReportsTap: _openSalesReports,

        onProductionReportsTap: _openProductionReports,

        onChangePasswordTap: () {
          Navigator.pop(context);

          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
          );
        },

        onLogoutTap: () async {
          Navigator.pop(context);

          await ref.read(authProvider.notifier).logout();
        },
      ),

      // TOP APP BAR
      appBar: AppBar(
        toolbarHeight: 40,
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromARGB(255, 12, 105, 4),
        foregroundColor: Colors.white,
        elevation: 0,

        leadingWidth: 48,
        leading: Builder(
          builder: (context) {
            return IconButton(
              tooltip: 'Open menu',
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              icon: const Icon(Icons.menu, size: 24),
            );
          },
        ),

        title: const Text(
          'Sales Reports',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        // FILTER ICON
        // ONLINE/OFFLINE INDICATOR + FILTER ICON
        actions: [
          CompositedTransformTarget(
            link: _filterLayerLink,
            child: SizedBox(
              width: 125,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: -2,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 26,
                      ),
                      tooltip: 'Report filters',
                      onPressed: _showFilters,
                      icon: const Icon(Icons.filter_list, size: 23),
                    ),
                  ),
                  const Positioned(
                    top: -2,
                    left: 70,
                    child: ConnectionStatusIndicator(),
                  ),

                  Positioned(
                    bottom: 0,
                    child: Text(
                      filterDateRange,
                      style: const TextStyle(
                        fontSize: 7,
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],

        // REPORT TABS
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(42),
          child: Container(
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF008000),
              borderRadius: BorderRadius.circular(5),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              indicatorColor: Colors.blueAccent,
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

      // REPORT CONTENT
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
