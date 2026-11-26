import 'package:abig/providers/sales_providers.dart';
import 'package:flutter/material.dart';

import 'salesWidgets/sales_report_filters.dart';
import 'salesWidgets/sales_report_mtd.dart';
import 'salesWidgets/sales_report_mtd_sku.dart';
import 'salesWidgets/sales_report_ytd.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class SalesReportScreen extends ConsumerStatefulWidget {
  const SalesReportScreen({super.key});

  @override
  ConsumerState<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends ConsumerState<SalesReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  // YEAR FILTER

  void _onYearChanged(int value) {
    setState(() {
      selectedYear = value;

      selectedMonth = selectedMonth.clamp(1, maxMonth);

      monthFrom = 1;
      monthTo = maxMonth;
    });
  }

  // MONTH FILTER

  void _onMonthChanged(int value) {
    setState(() {
      selectedMonth = value;
    });
  }

  // FROM MONTH FILTER

  void _onMonthFromChanged(int value) {
    setState(() {
      monthFrom = value;

      if (monthTo < monthFrom) {
        monthTo = monthFrom;
      }
    });
  }

  // TO MONTH FILTER

  void _onMonthToChanged(int value) {
    setState(() {
      monthTo = value;
    });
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
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: primary,
          labelColor: primary,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'MTD'),
            Tab(text: 'MTD by SKU'),
            Tab(text: 'YTD'),
            Tab(text: 'YTD by SKU'),
          ],
        ),
      ),
      body: Column(
        children: [
          SalesReportFilters(
            selectedTab: selectedTab,
            selectedYear: selectedYear,
            selectedMonth: selectedMonth,
            monthFrom: monthFrom,
            monthTo: monthTo,
            maxMonth: maxMonth,
            onYearChanged: _onYearChanged,
            onMonthChanged: _onMonthChanged,
            onMonthFromChanged: _onMonthFromChanged,
            onMonthToChanged: _onMonthToChanged,
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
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
          ),
        ],
      ),
    );
  }
}
