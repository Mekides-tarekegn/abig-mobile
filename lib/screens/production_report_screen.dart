import 'package:abig/screens/dashboardWidgets/connection_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';

import 'change_password_screen.dart';
import 'dashboard_drawer.dart';

import 'productionWidgets/production_report_tab_content.dart';
import 'productionWidgets/production_report_filters.dart';

class ProductionReportScreen extends ConsumerStatefulWidget {
  const ProductionReportScreen({super.key});

  @override
  ConsumerState<ProductionReportScreen> createState() =>
      _ProductionReportScreenState();
}

class _ProductionReportScreenState extends ConsumerState<ProductionReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late int _year;
  late int _month;
  late int _monthFrom;
  late int _monthTo;

  int _selectedTab = 0;

  final LayerLink _filterLayerLink = LayerLink();
  OverlayEntry? _filterOverlay;

  bool get _isYtd => _selectedTab >= 2;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    _year = now.year;
    _month = now.month;
    _monthFrom = 1;
    _monthTo = now.month;

    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_handleTabChange);
  }

  // TAB CHANGE

  void _handleTabChange() {
    if (_selectedTab != _tabController.index &&
        !_tabController.indexIsChanging) {
      setState(() {
        _selectedTab = _tabController.index;
      });

      _filterOverlay?.markNeedsBuild();
    }
  }

  // CHANGE YEAR

  void _changeYear(int value) {
    final now = DateTime.now();

    setState(() {
      _year = value;

      final maxMonth = value == now.year ? now.month : 12;

      _month = maxMonth;
      _monthFrom = 1;
      _monthTo = maxMonth;
    });

    _filterOverlay?.markNeedsBuild();
  }

  // FILTER POPUP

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
                  child: ProductionReportFilters(
                    year: _year,
                    month: _month,
                    monthFrom: _monthFrom,
                    monthTo: _monthTo,
                    isYtd: _isYtd,

                    onYearChanged: _changeYear,

                    onMonthChanged: (value) {
                      setState(() => _month = value);
                    },

                    onMonthFromChanged: (value) {
                      setState(() => _monthFrom = value);
                    },

                    onMonthToChanged: (value) {
                      setState(() => _monthTo = value);
                    },

                    onApply: _closeFilters,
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

  String get _filterDateRange {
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

    final startDate = DateTime(_year, _isYtd ? _monthFrom : _month, 1);

    final endDate = DateTime(_year, (_isYtd ? _monthTo : _month) + 1, 0);

    String formatDate(DateTime date) {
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
    // Close drawer
    Navigator.pop(context);

    // Open sales reports
    Navigator.pushNamed(context, '/sales-reports');
  }

  void _openProductionReports() {
    Navigator.pop(context);
  }

  // DISPOSE

  @override
  void dispose() {
    _closeFilters();

    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();

    super.dispose();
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

        // THREE-LINE MENU ICON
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
          'Production Reports',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),

        // FILTER ICON + DATE RANGE
        actions: [
          CompositedTransformTarget(
            link: _filterLayerLink,
            child: SizedBox(
              width: 125,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Filter button
                  Positioned(
                    top: -2,
                    left: 30,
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

                  // Online / Offline icon beside filter
                  const Positioned(
                    top: -2,
                    left: 70,
                    child: ConnectionStatusIndicator(),
                  ),

                  // Date range below both icons
                  Positioned(
                    bottom: 0,
                    child: Text(
                      _filterDateRange,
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
        children: List.generate(
          4,
          (index) => ProductionReportTabContent(
            tabIndex: index,
            year: _year,
            month: _month,
            monthFrom: _monthFrom,
            monthTo: _monthTo,
          ),
        ),
      ),
    );
  }
}
