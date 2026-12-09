import 'package:abig/screens/dashboardWidgets/asku_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/sales_providers.dart';
import '../../providers/production_report_providers.dart';

import 'change_password_screen.dart';
import 'dashboard_fallback.dart';
import 'dashboard_filter_dialogs.dart';
import 'dashboard_report_sections.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  static const Color primaryColor = Color(0xFF1755A5);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final DateTime _now = DateTime.now();
  final DashboardFallbackTracker _fallback = DashboardFallbackTracker();

  // Sales filters
  late int _salesMtdYear = _now.year;
  late int _salesMtdMonth = _now.month;

  late int _salesMtdSkuYear = _now.year;
  late int _salesMtdSkuMonth = _now.month;

  late int _salesYtdYear = _now.year;
  late int _salesYtdMonthFrom = 1;
  late int _salesYtdMonthTo = _now.month;

  late int _salesYtdSkuYear = _now.year;
  late int _salesYtdSkuMonthFrom = 1;
  late int _salesYtdSkuMonthTo = _now.month;

  // Production filters
  late int _productionMtdYear = _now.year;
  late int _productionMtdMonth = _now.month;

  late int _productionMtdSkuYear = _now.year;
  late int _productionMtdSkuMonth = _now.month;

  late int _productionYtdYear = _now.year;
  late int _productionYtdMonthFrom = 1;
  late int _productionYtdMonthTo = _now.month;

  late int _productionYtdSkuYear = _now.year;
  late int _productionYtdSkuMonthFrom = 1;
  late int _productionYtdSkuMonthTo = _now.month;

  int _maxMonthForYear(int year) {
    return year == _now.year ? _now.month : 12;
  }

  void _resetFallback(String key) {
    _fallback.reset(key);
  }

  // =========================================================
  // SALES FILTERS
  // =========================================================

  void _showSalesMtdFilter(LayerLink anchorLink) {
    DashboardFilterDialogs.showSalesMtd(
      context: context,
      anchorLink: anchorLink,
      year: _salesMtdYear,
      month: _salesMtdMonth,
      maxMonth: _maxMonthForYear(_salesMtdYear),
      onApply: (values) {
        setState(() {
          _salesMtdYear = values[0];
          _salesMtdMonth = values[1];
          _resetFallback('salesMtd');
        });
      },
    );
  }

  void _showSalesMtdSkuFilter(LayerLink anchorLink) {
    DashboardFilterDialogs.showSalesMtdSku(
      context: context,
      anchorLink: anchorLink,
      year: _salesMtdSkuYear,
      month: _salesMtdSkuMonth,
      maxMonth: _maxMonthForYear(_salesMtdSkuYear),
      onApply: (values) {
        setState(() {
          _salesMtdSkuYear = values[0];
          _salesMtdSkuMonth = values[1];
          _resetFallback('salesMtdSku');
        });
      },
    );
  }

  void _showSalesYtdFilter(LayerLink anchorLink) {
    DashboardFilterDialogs.showSalesYtd(
      context: context,
      anchorLink: anchorLink,
      year: _salesYtdYear,
      monthFrom: _salesYtdMonthFrom,
      monthTo: _salesYtdMonthTo,
      maxMonth: _maxMonthForYear(_salesYtdYear),
      onApply: (values) {
        setState(() {
          _salesYtdYear = values[0];
          _salesYtdMonthFrom = values[1];
          _salesYtdMonthTo = values[2];
          _resetFallback('salesYtd');
        });
      },
    );
  }

  void _showSalesYtdSkuFilter(LayerLink anchorLink) {
    DashboardFilterDialogs.showSalesYtdSku(
      context: context,
      anchorLink: anchorLink,
      year: _salesYtdSkuYear,
      monthFrom: _salesYtdSkuMonthFrom,
      monthTo: _salesYtdSkuMonthTo,
      maxMonth: _maxMonthForYear(_salesYtdSkuYear),
      onApply: (values) {
        setState(() {
          _salesYtdSkuYear = values[0];
          _salesYtdSkuMonthFrom = values[1];
          _salesYtdSkuMonthTo = values[2];
          _resetFallback('salesYtdSku');
        });
      },
    );
  }

  // =========================================================
  // PRODUCTION FILTERS
  // =========================================================

  void _showProductionMtdFilter(LayerLink anchorLink) {
    DashboardFilterDialogs.showProductionMtd(
      context: context,
      anchorLink: anchorLink,
      title: 'Production MTD Filter',
      year: _productionMtdYear,
      month: _productionMtdMonth,
      onYearChanged: (value) {
        setState(() => _productionMtdYear = value);
      },
      onMonthChanged: (value) {
        setState(() => _productionMtdMonth = value);
      },
      onApply: () {
        setState(() => _resetFallback('productionMtd'));
      },
    );
  }

  void _showProductionMtdSkuFilter(LayerLink anchorLink) {
    DashboardFilterDialogs.showProductionMtd(
      context: context,
      anchorLink: anchorLink,
      title: 'Production MTD by SKU Filter',
      year: _productionMtdSkuYear,
      month: _productionMtdSkuMonth,
      onYearChanged: (value) {
        setState(() => _productionMtdSkuYear = value);
      },
      onMonthChanged: (value) {
        setState(() => _productionMtdSkuMonth = value);
      },
      onApply: () {
        setState(() => _resetFallback('productionMtdSku'));
      },
    );
  }

  void _showProductionYtdFilter(LayerLink anchorLink) {
    DashboardFilterDialogs.showProductionYtd(
      context: context,
      anchorLink: anchorLink,
      title: 'Production YTD Filter',
      year: _productionYtdYear,
      monthFrom: _productionYtdMonthFrom,
      monthTo: _productionYtdMonthTo,
      onYearChanged: (value) {
        setState(() => _productionYtdYear = value);
      },
      onMonthFromChanged: (value) {
        setState(() => _productionYtdMonthFrom = value);
      },
      onMonthToChanged: (value) {
        setState(() => _productionYtdMonthTo = value);
      },
      onApply: () {
        setState(() => _resetFallback('productionYtd'));
      },
    );
  }

  void _showProductionYtdSkuFilter(LayerLink anchorLink) {
    DashboardFilterDialogs.showProductionYtd(
      context: context,
      anchorLink: anchorLink,
      title: 'Production YTD by SKU Filter',
      year: _productionYtdSkuYear,
      monthFrom: _productionYtdSkuMonthFrom,
      monthTo: _productionYtdSkuMonthTo,
      onYearChanged: (value) {
        setState(() => _productionYtdSkuYear = value);
      },
      onMonthFromChanged: (value) {
        setState(() => _productionYtdSkuMonthFrom = value);
      },
      onMonthToChanged: (value) {
        setState(() => _productionYtdSkuMonthTo = value);
      },
      onApply: () {
        setState(() => _resetFallback('productionYtdSku'));
      },
    );
  }

  // =========================================================
  // FALLBACK DATE UPDATES
  // =========================================================

  void _onFallbackDate(String key, int year, int month) {
    if (!mounted) return;

    setState(() {
      switch (key) {
        case 'salesMtd':
          _salesMtdYear = year;
          _salesMtdMonth = month;
          break;
        case 'salesMtdSku':
          _salesMtdSkuYear = year;
          _salesMtdSkuMonth = month;
          break;
        case 'salesYtd':
          _salesYtdYear = year;
          _salesYtdMonthTo = month;
          break;
        case 'salesYtdSku':
          _salesYtdSkuYear = year;
          _salesYtdSkuMonthTo = month;
          break;
        case 'productionMtd':
          _productionMtdYear = year;
          _productionMtdMonth = month;
          break;
        case 'productionMtdSku':
          _productionMtdSkuYear = year;
          _productionMtdSkuMonth = month;
          break;
        case 'productionYtd':
          _productionYtdYear = year;
          _productionYtdMonthTo = month;
          break;
        case 'productionYtdSku':
          _productionYtdSkuYear = year;
          _productionYtdSkuMonthTo = month;
          break;
      }
    });
  }

  // =========================================================
  // RETRY ACTIONS
  // =========================================================

  void _retrySalesMtd() {
    _resetFallback('salesMtd');
    ref.invalidate(
      salesMtdProvider(
        SalesMtdParams(year: _salesMtdYear, month: _salesMtdMonth),
      ),
    );
  }

  void _retrySalesMtdSku() {
    _resetFallback('salesMtdSku');
    ref.invalidate(
      salesMtdSkuProvider(
        SalesMtdParams(year: _salesMtdSkuYear, month: _salesMtdSkuMonth),
      ),
    );
  }

  void _retrySalesYtd() {
    _resetFallback('salesYtd');
    ref.invalidate(
      salesYtdProvider(
        SalesYtdParams(
          year: _salesYtdYear,
          monthFrom: _salesYtdMonthFrom,
          monthTo: _salesYtdMonthTo,
        ),
      ),
    );
  }

  void _retrySalesYtdSku() {
    _resetFallback('salesYtdSku');
    ref.invalidate(
      salesYtdSkuProvider(
        SalesYtdParams(
          year: _salesYtdSkuYear,
          monthFrom: _salesYtdSkuMonthFrom,
          monthTo: _salesYtdSkuMonthTo,
        ),
      ),
    );
  }

  void _retryProductionMtd() {
    _resetFallback('productionMtd');
    ref.invalidate(
      productionMtdProvider(
        MtdReportFilter(year: _productionMtdYear, month: _productionMtdMonth),
      ),
    );
  }

  void _retryProductionMtdSku() {
    _resetFallback('productionMtdSku');
    ref.invalidate(
      productionMtdBySkuProvider(
        MtdReportFilter(
          year: _productionMtdSkuYear,
          month: _productionMtdSkuMonth,
        ),
      ),
    );
  }

  void _retryProductionYtd() {
    _resetFallback('productionYtd');
    ref.invalidate(
      productionYtdProvider(
        YtdReportFilter(
          year: _productionYtdYear,
          monthFrom: _productionYtdMonthFrom,
          monthTo: _productionYtdMonthTo,
        ),
      ),
    );
  }

  void _retryProductionYtdSku() {
    _resetFallback('productionYtdSku');
    ref.invalidate(
      productionYtdBySkuProvider(
        YtdReportFilter(
          year: _productionYtdSkuYear,
          monthFrom: _productionYtdSkuMonthFrom,
          monthTo: _productionYtdSkuMonthTo,
        ),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final chartHeight = (screenHeight * 0.42).clamp(280.0, 360.0).toDouble();

    // Sales providers
    final salesMtdAsync = ref.watch(
      salesMtdProvider(
        SalesMtdParams(year: _salesMtdYear, month: _salesMtdMonth),
      ),
    );

    final salesMtdSkuAsync = ref.watch(
      salesMtdSkuProvider(
        SalesMtdParams(year: _salesMtdSkuYear, month: _salesMtdSkuMonth),
      ),
    );

    final salesYtdAsync = ref.watch(
      salesYtdProvider(
        SalesYtdParams(
          year: _salesYtdYear,
          monthFrom: _salesYtdMonthFrom,
          monthTo: _salesYtdMonthTo,
        ),
      ),
    );

    final salesYtdSkuAsync = ref.watch(
      salesYtdSkuProvider(
        SalesYtdParams(
          year: _salesYtdSkuYear,
          monthFrom: _salesYtdSkuMonthFrom,
          monthTo: _salesYtdSkuMonthTo,
        ),
      ),
    );

    // Production providers
    final productionMtdAsync = ref.watch(
      productionMtdProvider(
        MtdReportFilter(year: _productionMtdYear, month: _productionMtdMonth),
      ),
    );

    final productionMtdSkuAsync = ref.watch(
      productionMtdBySkuProvider(
        MtdReportFilter(
          year: _productionMtdSkuYear,
          month: _productionMtdSkuMonth,
        ),
      ),
    );

    final productionYtdAsync = ref.watch(
      productionYtdProvider(
        YtdReportFilter(
          year: _productionYtdYear,
          monthFrom: _productionYtdMonthFrom,
          monthTo: _productionYtdMonthTo,
        ),
      ),
    );

    final productionYtdSkuAsync = ref.watch(
      productionYtdBySkuProvider(
        YtdReportFilter(
          year: _productionYtdSkuYear,
          monthFrom: _productionYtdSkuMonthFrom,
          monthTo: _productionYtdSkuMonthTo,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ASKU Header
            Stack(
              children: [
                const AskuHeader(),

                // Keep the existing profile menu functional
                Positioned(
                  right: 10,
                  top: 10,
                  child: PopupMenuButton<String>(
                    tooltip: 'Profile options',
                    position: PopupMenuPosition.under,
                    color: const Color.fromARGB(255, 255, 252, 252),
                    surfaceTintColor: const Color.fromARGB(255, 252, 248, 248),
                    elevation: 5,

                    constraints: const BoxConstraints(
                      minWidth: 195,
                      maxWidth: 205,
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),

                    menuPadding: const EdgeInsets.all(5),

                    onSelected: (value) async {
                      if (value == 'change_password') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChangePasswordScreen(),
                          ),
                        );
                      } else if (value == 'logout') {
                        await ref.read(authProvider.notifier).logout();
                      }
                    },

                    itemBuilder: (context) => [
                      PopupMenuItem<String>(
                        enabled: false,
                        padding: EdgeInsets.zero,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFCFA),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFD5E2D7),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ChangePasswordScreen(),
                                    ),
                                  );
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.lock_outline_rounded,
                                        size: 18,
                                        color: Color(0xFF245B35),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Change Password',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF292F36),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              Divider(
                                height: 1,
                                thickness: 0.8,
                                color: const Color(0xFFDCE5DD),
                              ),

                              InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () async {
                                  Navigator.pop(context);
                                  await ref
                                      .read(authProvider.notifier)
                                      .logout();
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.logout_rounded,
                                        size: 18,
                                        color: Color(0xFF245B35),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Logout',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF292F36),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF4FB),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFD6E4F5)),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: 23,
                        color: Color(0xFF1755A5),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
                child: DashboardReportSections(
                  fallback: _fallback,
                  chartHeight: chartHeight,

                  salesMtdAsync: salesMtdAsync,
                  salesMtdSkuAsync: salesMtdSkuAsync,
                  salesYtdAsync: salesYtdAsync,
                  salesYtdSkuAsync: salesYtdSkuAsync,

                  productionMtdAsync: productionMtdAsync,
                  productionMtdSkuAsync: productionMtdSkuAsync,
                  productionYtdAsync: productionYtdAsync,
                  productionYtdSkuAsync: productionYtdSkuAsync,

                  salesMtdYear: _salesMtdYear,
                  salesMtdMonth: _salesMtdMonth,
                  salesMtdSkuYear: _salesMtdSkuYear,
                  salesMtdSkuMonth: _salesMtdSkuMonth,

                  salesYtdYear: _salesYtdYear,
                  salesYtdMonthFrom: _salesYtdMonthFrom,
                  salesYtdMonthTo: _salesYtdMonthTo,
                  salesYtdSkuYear: _salesYtdSkuYear,
                  salesYtdSkuMonthFrom: _salesYtdSkuMonthFrom,
                  salesYtdSkuMonthTo: _salesYtdSkuMonthTo,

                  productionMtdYear: _productionMtdYear,
                  productionMtdMonth: _productionMtdMonth,
                  productionMtdSkuYear: _productionMtdSkuYear,
                  productionMtdSkuMonth: _productionMtdSkuMonth,

                  productionYtdYear: _productionYtdYear,
                  productionYtdMonthFrom: _productionYtdMonthFrom,
                  productionYtdMonthTo: _productionYtdMonthTo,
                  productionYtdSkuYear: _productionYtdSkuYear,
                  productionYtdSkuMonthFrom: _productionYtdSkuMonthFrom,
                  productionYtdSkuMonthTo: _productionYtdSkuMonthTo,

                  onSalesMtdFilter: _showSalesMtdFilter,
                  onSalesMtdSkuFilter: _showSalesMtdSkuFilter,
                  onSalesYtdFilter: _showSalesYtdFilter,
                  onSalesYtdSkuFilter: _showSalesYtdSkuFilter,

                  onProductionMtdFilter: _showProductionMtdFilter,
                  onProductionMtdSkuFilter: _showProductionMtdSkuFilter,
                  onProductionYtdFilter: _showProductionYtdFilter,
                  onProductionYtdSkuFilter: _showProductionYtdSkuFilter,

                  onFallbackDate: _onFallbackDate,

                  onRetrySalesMtd: _retrySalesMtd,
                  onRetrySalesMtdSku: _retrySalesMtdSku,
                  onRetrySalesYtd: _retrySalesYtd,
                  onRetrySalesYtdSku: _retrySalesYtdSku,

                  onRetryProductionMtd: _retryProductionMtd,
                  onRetryProductionMtdSku: _retryProductionMtdSku,
                  onRetryProductionYtd: _retryProductionYtd,
                  onRetryProductionYtdSku: _retryProductionYtdSku,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
