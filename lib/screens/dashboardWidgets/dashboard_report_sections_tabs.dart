part of 'dashboard_report_sections.dart';

// ======================================================
// DASHBOARD CHART GROUPS
// ======================================================

enum _DashboardChartGroup { sales, production, performance }

// ======================================================
// DASHBOARD OVERVIEW TABS
// ======================================================

mixin _DashboardReportSectionsTabs on State<DashboardReportSections> {
  int _selectedOverview = 0;

  final Set<_DashboardChartGroup> _selectedDashboardChartGroups = {
    _DashboardChartGroup.sales,
    _DashboardChartGroup.production,
    _DashboardChartGroup.performance,
  };

  static const _tabTitles = ['Dashboard', 'Sales', 'Production', 'Performance'];

  static const _tabIcons = [
    Icons.dashboard_outlined,
    Icons.trending_up,
    Icons.factory_outlined,
    Icons.bar_chart_rounded,
  ];

  Widget _overviewTab({required int index, required bool selected}) {
    final color = selected ? const Color(0xFF0C6904) : const Color(0xFF666666);

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedOverview = index;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 35),
            padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? color : Colors.transparent,
                  width: 2.5,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_tabIcons[index], size: 15, color: color),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _tabTitles[index],
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.05,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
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
        children: List.generate(
          _tabTitles.length,
          (index) =>
              _overviewTab(index: index, selected: _selectedOverview == index),
        ),
      ),
    );
  }
}
