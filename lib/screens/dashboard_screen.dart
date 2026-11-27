import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/sales_providers.dart';
import '../../providers/production_report_providers.dart';

import 'change_password_screen.dart';
import 'dashboardWidgets/dashboard_area_chart.dart';
import 'dashboard_drawer.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  static const Color primaryColor = Color(0xFF1755A5);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    _selectedYear = DateTime.now().year;
  }

  int get _selectedMonth {
    final now = DateTime.now();
    return _selectedYear == now.year ? now.month : 12;
  }

  List<int> get _availableYears {
    final currentYear = DateTime.now().year;
    return List.generate(10, (index) => currentYear - index);
  }

  // NAVIGATION

  void _openDashboard() {
    Navigator.pop(context);
  }

  void _openSalesReports() {
    Navigator.pop(context);
    Navigator.pushNamed(context, '/sales-reports');
  }

  void _openProductionReports() {
    Navigator.pop(context);
    Navigator.pushNamed(context, '/production-reports');
  }

  // SETTINGS BOTTOM SHEET

  void _openSettingsMenu() {
    Navigator.pop(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Settings',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                ListTile(
                  leading: const Icon(
                    Icons.lock_outline,
                    color: DashboardScreen.primaryColor,
                  ),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);

                    await ref.read(authProvider.notifier).logout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.value;

    final companyName = user?.companyCode ?? 'ASKU';

    // SALES DATA
    final salesAsync = ref.watch(
      salesYtdProvider(
        SalesYtdParams(
          year: _selectedYear,
          monthFrom: 1,
          monthTo: _selectedMonth,
        ),
      ),
    );

    // PRODUCTION DATA
    final productionAsync = ref.watch(
      productionYtdProvider(
        YtdReportFilter(
          year: _selectedYear,
          monthFrom: 1,
          monthTo: _selectedMonth,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      // SIDEBAR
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
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // COMPANY AND YEAR FILTER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        companyName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: DashboardScreen.primaryColor,
                        ),
                      ),
                      const Text(
                        'Sales & Production Overview',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _selectedYear,
                        isDense: true,
                        icon: const Icon(Icons.keyboard_arrow_down, size: 18),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                        items: _availableYears.map((year) {
                          return DropdownMenuItem<int>(
                            value: year,
                            child: Text('$year'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedYear = value;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 5),

              // SALES CHART
              salesAsync.when(
                loading: () => const _ChartLoadingCard(title: 'Sales'),
                error: (error, stack) =>
                    _ChartErrorCard(title: 'Sales', error: error.toString()),
                data: (report) {
                  final rows = report.rows;

                  return DashboardAreaChart(
                    title: 'Sales',
                    subtitle: 'Monthly sales performance',
                    values: rows.map((row) => row.totalPcs).toList(),
                    labels: rows.map((row) => row.month).toList(),
                    lineColor: const Color(0xFF008577),
                    areaColor: const Color(0xFF008577),
                    dataAsOf: report.dataAsOf,
                  );
                },
              ),

              const SizedBox(height: 5),

              // PRODUCTION CHART
              productionAsync.when(
                loading: () => const _ChartLoadingCard(title: 'Production'),
                error: (error, stack) => _ChartErrorCard(
                  title: 'Production',
                  error: error.toString(),
                ),
                data: (report) {
                  final rows = report.rows;

                  return DashboardAreaChart(
                    title: 'Production',
                    subtitle: 'Monthly production performance',
                    values: rows.map((row) => row.totalPcs.toDouble()).toList(),
                    labels: rows.map((row) => row.month).toList(),
                    lineColor: const Color(0xFF2878C7),
                    areaColor: const Color(0xFF2878C7),
                    dataAsOf: report.dataAsOf,
                  );
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// CHART LOADING CARD

class _ChartLoadingCard extends StatelessWidget {
  final String title;

  const _ChartLoadingCard({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 230,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE0E6EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          const Spacer(),
        ],
      ),
    );
  }
}

// CHART ERROR CARD

class _ChartErrorCard extends StatelessWidget {
  final String title;
  final String error;

  const _ChartErrorCard({required this.title, required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),

          const SizedBox(height: 12),

          Text(
            'Could not load chart data.',
            style: TextStyle(color: Colors.red.shade700, fontSize: 12),
          ),

          const SizedBox(height: 5),

          Text(
            error,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.grey, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
