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
  int _selectedYear = DateTime.now().year;

  int _salesYear = DateTime.now().year;
  int _salesMonthTo = DateTime.now().month;

  int _productionYear = DateTime.now().year;
  int _productionMonthTo = DateTime.now().month;

  static const int _maxFallbackAttempts = 12;

  int _salesFallbackAttempts = 0;
  int _productionFallbackAttempts = 0;

  bool _salesFallbackInProgress = false;
  bool _productionFallbackInProgress = false;

  List<int> get _availableYears {
    final currentYear = DateTime.now().year;
    return List.generate(10, (index) => currentYear - index);
  }

  // ============================================
  // AUTOMATIC SALES FALLBACK
  // ============================================

  void _fallbackSales() {
    if (!mounted ||
        _salesFallbackInProgress ||
        _salesFallbackAttempts >= _maxFallbackAttempts) {
      return;
    }

    _salesFallbackInProgress = true;

    setState(() {
      _salesFallbackAttempts++;

      final previousMonth = DateTime(_salesYear, _salesMonthTo - 1);

      _salesYear = previousMonth.year;
      _salesMonthTo = previousMonth.month;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _salesFallbackInProgress = false;
      }
    });
  }

  // ============================================
  // AUTOMATIC PRODUCTION FALLBACK
  // ============================================

  void _fallbackProduction() {
    if (!mounted ||
        _productionFallbackInProgress ||
        _productionFallbackAttempts >= _maxFallbackAttempts) {
      return;
    }

    _productionFallbackInProgress = true;

    setState(() {
      _productionFallbackAttempts++;

      final previousMonth = DateTime(_productionYear, _productionMonthTo - 1);

      _productionYear = previousMonth.year;
      _productionMonthTo = previousMonth.month;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _productionFallbackInProgress = false;
      }
    });
  }

  // ============================================
  // MANUAL YEAR CHANGE
  // ============================================

  void _changeYear(int year) {
    final now = DateTime.now();
    final month = year == now.year ? now.month : 12;

    setState(() {
      _selectedYear = year;

      _salesYear = year;
      _salesMonthTo = month;
      _salesFallbackAttempts = 0;
      _salesFallbackInProgress = false;

      _productionYear = year;
      _productionMonthTo = month;
      _productionFallbackAttempts = 0;
      _productionFallbackInProgress = false;
    });
  }

  // ============================================
  // NAVIGATION
  // ============================================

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

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.value;

    final companyName = user?.companyCode ?? 'ASKU';

    final screenHeight = MediaQuery.sizeOf(context).height;

    final chartHeight = (screenHeight * 0.42).clamp(280.0, 360.0).toDouble();

    // ============================================
    // SALES DATA
    // ============================================

    final salesAsync = ref.watch(
      salesYtdProvider(
        SalesYtdParams(year: _salesYear, monthFrom: 1, monthTo: _salesMonthTo),
      ),
    );

    // ============================================
    // PRODUCTION DATA
    // ============================================

    final productionAsync = ref.watch(
      productionYtdProvider(
        YtdReportFilter(
          year: _productionYear,
          monthFrom: 1,
          monthTo: _productionMonthTo,
        ),
      ),
    );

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
        backgroundColor: const Color.fromARGB(255, 12, 105, 4),
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.35, 0.35, 1.0], // Increased from 0.2 to 0.35
              colors: [
                Color.fromARGB(255, 62, 39, 35),
                Color.fromARGB(255, 62, 39, 35),
                Color.fromARGB(255, 12, 105, 4),
                Color.fromARGB(255, 12, 105, 4),
              ],
            ),
          ),
        ),

        title: const Text(
          'Home',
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
                            _changeYear(value);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 5),

              // ============================================
              // SALES CHART
              // ============================================
              salesAsync.when(
                loading: () =>
                    _ChartLoadingCard(title: 'Sales', height: chartHeight),

                error: (error, stack) {
                  if (_salesFallbackAttempts < _maxFallbackAttempts) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _fallbackSales();
                    });

                    return _ChartLoadingCard(
                      title: 'Sales',
                      height: chartHeight,
                    );
                  }

                  return _ChartErrorCard(
                    title: 'Sales',
                    height: chartHeight,
                    onRetry: () {
                      setState(() {
                        _salesFallbackAttempts = 0;
                      });

                      ref.invalidate(
                        salesYtdProvider(
                          SalesYtdParams(
                            year: _salesYear,
                            monthFrom: 1,
                            monthTo: _salesMonthTo,
                          ),
                        ),
                      );
                    },
                  );
                },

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
                    height: chartHeight,
                  );
                },
              ),

              const SizedBox(height: 5),

              // ============================================
              // PRODUCTION CHART
              // ============================================
              productionAsync.when(
                loading: () =>
                    _ChartLoadingCard(title: 'Production', height: chartHeight),

                error: (error, stack) {
                  if (_productionFallbackAttempts < _maxFallbackAttempts) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _fallbackProduction();
                    });

                    return _ChartLoadingCard(
                      title: 'Production',
                      height: chartHeight,
                    );
                  }

                  return _ChartErrorCard(
                    title: 'Production',
                    height: chartHeight,
                    onRetry: () {
                      setState(() {
                        _productionFallbackAttempts = 0;
                      });

                      ref.invalidate(
                        productionYtdProvider(
                          YtdReportFilter(
                            year: _productionYear,
                            monthFrom: 1,
                            monthTo: _productionMonthTo,
                          ),
                        ),
                      );
                    },
                  );
                },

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
                    height: chartHeight,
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

// ============================================
// CHART LOADING CARD
// ============================================

class _ChartLoadingCard extends StatelessWidget {
  final String title;
  final double height;

  const _ChartLoadingCard({required this.title, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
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

// ============================================
// CHART ERROR CARD
// ============================================

class _ChartErrorCard extends StatelessWidget {
  final String title;
  final double height;
  final VoidCallback onRetry;

  const _ChartErrorCard({
    required this.title,
    required this.height,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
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
            'Could not load chart data for this date range.',
            style: TextStyle(color: Colors.red.shade700, fontSize: 12),
          ),
          const Spacer(),
          const Center(
            child: Icon(Icons.cloud_off_outlined, size: 30, color: Colors.grey),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}
