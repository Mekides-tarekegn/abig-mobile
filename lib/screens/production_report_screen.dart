import 'package:flutter/material.dart';

import 'productionWidgets/production_report_tab_content.dart';
import 'productionWidgets/production_report_filters.dart';

class ProductionReportScreen extends StatefulWidget {
  const ProductionReportScreen({super.key});

  @override
  State<ProductionReportScreen> createState() => _ProductionReportScreenState();
}

class _ProductionReportScreenState extends State<ProductionReportScreen>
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

  void _handleTabChange() {
    if (_selectedTab != _tabController.index &&
        !_tabController.indexIsChanging) {
      setState(() {
        _selectedTab = _tabController.index;
      });

      _filterOverlay?.markNeedsBuild();
    }
  }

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
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeFilters,
                child: const SizedBox.expand(),
              ),
            ),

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

  @override
  void dispose() {
    _closeFilters();
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Production Reports',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          CompositedTransformTarget(
            link: _filterLayerLink,
            child: IconButton(
              tooltip: 'Filters',
              onPressed: _showFilters,
              icon: const Icon(Icons.filter_alt_outlined),
            ),
          ),
          const SizedBox(width: 5),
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
