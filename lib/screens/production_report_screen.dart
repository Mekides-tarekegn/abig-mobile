import 'package:flutter/material.dart';

import 'productionWidgets/production_report_tab_content.dart';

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
    if (_selectedTab != _tabController.index) {
      setState(() {
        _selectedTab = _tabController.index;
      });
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  // =========================================
  // MAIN SCREEN
  // =========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Production Reports',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(icon: Icon(Icons.calendar_view_day), text: 'Daily MTD'),
            Tab(icon: Icon(Icons.inventory_2_outlined), text: 'MTD by SKU'),
            Tab(icon: Icon(Icons.calendar_month), text: 'Monthly YTD'),
            Tab(icon: Icon(Icons.inventory_outlined), text: 'YTD by SKU'),
          ],
        ),
      ),

      body: Column(
        children: [
          _buildFilters(),

          Expanded(
            child: TabBarView(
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
          ),
        ],
      ),
    );
  }

  // =========================================
  // FILTERS
  // =========================================

  Widget _buildFilters() {
    final currentYear = DateTime.now().year;
    final currentMonth = DateTime.now().month;

    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // YEAR
          Expanded(
            child: _buildDropdown<int>(
              label: 'Year',
              value: _year,
              items: List.generate(10, (index) => currentYear - index),
              itemLabel: (value) => value.toString(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _year = value;

                  final maxMonth = value == currentYear ? currentMonth : 12;

                  _month = maxMonth;
                  _monthFrom = 1;
                  _monthTo = maxMonth;
                });
              },
            ),
          ),

          const SizedBox(width: 10),

          // MTD MONTH FILTER
          if (!_isYtd)
            Expanded(
              child: _buildDropdown<int>(
                label: 'Month',
                value: _month,
                items: List.generate(
                  _year == currentYear ? currentMonth : 12,
                  (index) => index + 1,
                ),
                itemLabel: _monthName,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _month = value;
                  });
                },
              ),
            )
          // YTD MONTH RANGE FILTERS
          else ...[
            Expanded(
              child: _buildDropdown<int>(
                label: 'From',
                value: _monthFrom,
                items: List.generate(_monthTo, (index) => index + 1),
                itemLabel: _monthName,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _monthFrom = value;
                  });
                },
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _buildDropdown<int>(
                label: 'To',
                value: _monthTo,
                items: List.generate(
                  _year == currentYear ? currentMonth : 12,
                  (index) => index + 1,
                ).where((month) => month >= _monthFrom).toList(),
                itemLabel: _monthName,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _monthTo = value;
                  });
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================
  // REUSABLE DROPDOWN
  // =========================================

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(itemLabel(item), overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // =========================================
  // MONTH NAMES
  // =========================================

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }
}
