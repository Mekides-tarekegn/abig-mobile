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

  // AUTOMATIC DATE FALLBACK
  int _fallbackAttempts = 0;
  static const int _maxFallbackAttempts = 12;

  bool _fallbackInProgress = false;

  bool get _automaticFallbackEnabled =>
      _fallbackAttempts < _maxFallbackAttempts;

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

  // AUTOMATICALLY MOVE BACK ONE MONTH

  void _goBackOneMonth(int tabIndex) {
    if (!mounted ||
        tabIndex != _selectedTab ||
        _fallbackInProgress ||
        !_automaticFallbackEnabled) {
      return;
    }

    _fallbackInProgress = true;

    setState(() {
      _fallbackAttempts++;

      if (_selectedTab < 2) {
        // MTD: previous calendar month.
        final previousMonth = DateTime(_year, _month - 1);

        _year = previousMonth.year;
        _month = previousMonth.month;
      } else {
        // YTD: move the ending month backward.
        if (_monthTo > _monthFrom) {
          _monthTo--;
        } else if (_monthFrom > 1) {
          _monthFrom--;
          _monthTo = _monthFrom;
        } else {
          // Continue into the previous year.
          _year--;
          _monthFrom = 12;
          _monthTo = 12;
        }

        _month = _monthTo;
      }
    });

    _filterOverlay?.markNeedsBuild();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fallbackInProgress = false;
    });
  }

  // RESET FALLBACK WHEN USER CHANGES FILTERS

  void _resetFallbackAttempts() {
    _fallbackAttempts = 0;
    _fallbackInProgress = false;
  }

  // CHANGE YEAR

  void _changeYear(int value) {
    final now = DateTime.now();

    setState(() {
      _resetFallbackAttempts();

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
                      setState(() {
                        _resetFallbackAttempts();
                        _month = value;
                      });
                    },

                    onMonthFromChanged: (value) {
                      setState(() {
                        _resetFallbackAttempts();
                        _monthFrom = value;
                      });
                    },

                    onMonthToChanged: (value) {
                      setState(() {
                        _resetFallbackAttempts();
                        _monthTo = value;
                      });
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

  // DISPLAY FILTER DATE RANGE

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
    Navigator.pop(context);
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _openSalesReports() {
    Navigator.pop(context);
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

      appBar: AppBar(
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromARGB(255, 12, 105, 4),
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.2, 0.2, 1.0], // Duplicate 0.2 creates a sharp line
              colors: [
                Color.fromARGB(255, 62, 39, 35), // Dark brown (0% to 20%)
                Color.fromARGB(
                  255,
                  62,
                  39,
                  35,
                ), // Dark brown ends sharply at 20%
                Color.fromARGB(255, 12, 105, 4), // Green starts sharply at 20%
                Color.fromARGB(255, 12, 105, 4), // Green (20% to 100%)
              ],
            ),
          ),
        ),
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
            onDateError: () => _goBackOneMonth(index),
            automaticFallbackEnabled: _automaticFallbackEnabled,
          ),
        ),
      ),
    );
  }
}
