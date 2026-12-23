import 'package:abig/screens/dashboardWidgets/asku_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/sales_providers.dart';
import '../../providers/production_report_providers.dart';

import 'change_password_screen.dart';
import 'dashboardWidgets/dashboard_fallback.dart';
import 'dashboardWidgets/dashboard_filter_dialogs.dart';
import 'dashboardWidgets/dashboard_report_sections.dart';
import 'logout_confirmation_dialog.dart';
part 'dashboardWidgets/dashboard_screen_actions.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  static const Color primaryColor = Color(0xFF1755A5);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with _DashboardScreenActions {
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

    final salesMtdOverallSkuAsync = ref.watch(
      salesMtdSkuProvider(
        SalesMtdParams(year: _salesMtdYear, month: _salesMtdMonth),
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

    final performanceSalesYtdAsync = ref.watch(
      salesYtdProvider(
        SalesYtdParams(
          year: _performanceYtdYear,
          monthFrom: _performanceYtdMonthFrom,
          monthTo: _performanceYtdMonthTo,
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

    final salesYtdOverallSkuAsync = ref.watch(
      salesYtdSkuProvider(
        SalesYtdParams(
          year: _salesYtdDetailYear,
          monthFrom: _salesYtdDetailMonth,
          monthTo: _salesYtdDetailMonth,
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

    final productionMtdOverallSkuAsync = ref.watch(
      productionMtdBySkuProvider(
        MtdReportFilter(year: _productionMtdYear, month: _productionMtdMonth),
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

    final performanceProductionYtdAsync = ref.watch(
      productionYtdProvider(
        YtdReportFilter(
          year: _performanceYtdYear,
          monthFrom: _performanceYtdMonthFrom,
          monthTo: _performanceYtdMonthTo,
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

    final productionYtdOverallSkuAsync = ref.watch(
      productionYtdBySkuProvider(
        YtdReportFilter(
          year: _productionYtdDetailYear,
          monthFrom: _productionYtdDetailMonth,
          monthTo: _productionYtdDetailMonth,
        ),
      ),
    );

    final salesMtdChartAsync = ref.watch(
      salesMtdProvider(
        SalesMtdParams(year: _chartSalesMtdYear, month: _chartSalesMtdMonth),
      ),
    );
    final salesMtdSkuChartAsync = ref.watch(
      salesMtdSkuProvider(
        SalesMtdParams(
          year: _chartSalesMtdSkuYear,
          month: _chartSalesMtdSkuMonth,
        ),
      ),
    );
    final salesYtdChartAsync = ref.watch(
      salesYtdProvider(
        SalesYtdParams(
          year: _chartSalesYtdYear,
          monthFrom: _chartSalesYtdMonthFrom,
          monthTo: _chartSalesYtdMonthTo,
        ),
      ),
    );
    final salesYtdSkuChartAsync = ref.watch(
      salesYtdSkuProvider(
        SalesYtdParams(
          year: _chartSalesYtdSkuYear,
          monthFrom: _chartSalesYtdSkuMonthFrom,
          monthTo: _chartSalesYtdSkuMonthTo,
        ),
      ),
    );
    final performanceSalesYtdChartAsync = ref.watch(
      salesYtdProvider(
        SalesYtdParams(
          year: _chartPerformanceYtdYear,
          monthFrom: _chartPerformanceYtdMonthFrom,
          monthTo: _chartPerformanceYtdMonthTo,
        ),
      ),
    );

    final productionMtdChartAsync = ref.watch(
      productionMtdProvider(
        MtdReportFilter(
          year: _chartProductionMtdYear,
          month: _chartProductionMtdMonth,
        ),
      ),
    );
    final productionMtdSkuChartAsync = ref.watch(
      productionMtdBySkuProvider(
        MtdReportFilter(
          year: _chartProductionMtdSkuYear,
          month: _chartProductionMtdSkuMonth,
        ),
      ),
    );
    final productionYtdChartAsync = ref.watch(
      productionYtdProvider(
        YtdReportFilter(
          year: _chartProductionYtdYear,
          monthFrom: _chartProductionYtdMonthFrom,
          monthTo: _chartProductionYtdMonthTo,
        ),
      ),
    );
    final productionYtdSkuChartAsync = ref.watch(
      productionYtdBySkuProvider(
        YtdReportFilter(
          year: _chartProductionYtdSkuYear,
          monthFrom: _chartProductionYtdSkuMonthFrom,
          monthTo: _chartProductionYtdSkuMonthTo,
        ),
      ),
    );
    final performanceProductionYtdChartAsync = ref.watch(
      productionYtdProvider(
        YtdReportFilter(
          year: _chartPerformanceYtdYear,
          monthFrom: _chartPerformanceYtdMonthFrom,
          monthTo: _chartPerformanceYtdMonthTo,
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF008577),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF008577),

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
                    right: 48,
                    top: 10,
                    child: CompositedTransformTarget(
                      link: _globalDateFilterLink,
                      child: InkWell(
                        key: _globalDateButtonKey,
                        borderRadius: BorderRadius.circular(8),
                        onTap: _showGlobalDateFilter,
                        child: Container(
                          margin: const EdgeInsets.only(top: 4),
                          height: 24,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 250, 249, 249),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color.fromARGB(255, 227, 227, 228),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_month_outlined,
                                size: 16,
                                color: Color(0xFF1755A5),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${_DashboardScreenActions._monthLabels[_globalMonth - 1]} $_globalYear',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1755A5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    right: 10,
                    top: 10,
                    child: PopupMenuButton<String>(
                      tooltip: 'Profile options',
                      position: PopupMenuPosition.under,
                      color: const Color.fromARGB(255, 250, 249, 249),
                      surfaceTintColor: const Color.fromARGB(
                        255,
                        250,
                        249,
                        249,
                      ),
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
                          final confirmed = await LogoutConfirmationDialog.show(
                            context,
                          );
                          if (confirmed && context.mounted) {
                            await ref.read(authProvider.notifier).logout();
                          }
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
                              color: const Color.fromARGB(255, 250, 249, 249),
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
                                    final confirmed =
                                        await LogoutConfirmationDialog.show(
                                          context,
                                        );
                                    if (confirmed && context.mounted) {
                                      await ref
                                          .read(authProvider.notifier)
                                          .logout();
                                    }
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
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF4FB),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFD6E4F5)),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          size: 20,
                          color: Color(0xFF1755A5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Expanded(
                child: ColoredBox(
                  color: const Color(0xFFF5F7FB),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
                    child: DashboardReportSections(
                      fallback: _fallback,
                      chartHeight: chartHeight,
                      tableData: DashboardReportViewData(
                        salesMtdAsync: salesMtdAsync,
                        salesMtdSkuAsync: salesMtdSkuAsync,
                        salesYtdAsync: salesYtdAsync,
                        salesYtdSkuAsync: salesYtdSkuAsync,
                        performanceSalesYtdAsync: performanceSalesYtdAsync,
                        productionMtdAsync: productionMtdAsync,
                        productionMtdSkuAsync: productionMtdSkuAsync,
                        productionYtdAsync: productionYtdAsync,
                        productionYtdSkuAsync: productionYtdSkuAsync,
                        performanceProductionYtdAsync:
                            performanceProductionYtdAsync,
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
                        performanceYtdYear: _performanceYtdYear,
                        performanceYtdMonthFrom: _performanceYtdMonthFrom,
                        performanceYtdMonthTo: _performanceYtdMonthTo,
                        onSalesMtdFilter: _showSalesMtdFilter,
                        onSalesMtdSkuFilter: _showSalesMtdSkuFilter,
                        onSalesYtdFilter: _showSalesYtdFilter,
                        onSalesYtdSkuFilter: _showSalesYtdSkuFilter,
                        onProductionMtdFilter: _showProductionMtdFilter,
                        onProductionMtdSkuFilter: _showProductionMtdSkuFilter,
                        onProductionYtdFilter: _showProductionYtdFilter,
                        onProductionYtdSkuFilter: _showProductionYtdSkuFilter,
                        onPerformanceFilter: _showPerformanceYtdFilter,
                        onFallbackDate: _onFallbackDate,
                        onRetrySalesMtd: () => _retrySalesMtd(),
                        onRetrySalesMtdSku: () => _retrySalesMtdSku(),
                        onRetrySalesYtd: () => _retrySalesYtd(),
                        onRetrySalesYtdSku: () => _retrySalesYtdSku(),
                        onRetryProductionMtd: () => _retryProductionMtd(),
                        onRetryProductionMtdSku: () => _retryProductionMtdSku(),
                        onRetryProductionYtd: () => _retryProductionYtd(),
                        onRetryProductionYtdSku: () => _retryProductionYtdSku(),
                        onRetryPerformanceSalesYtd: () =>
                            _retryPerformanceSalesYtd(),
                        onRetryPerformanceProductionYtd: () =>
                            _retryPerformanceProductionYtd(),
                      ),
                      chartData: DashboardReportViewData(
                        salesMtdAsync: salesMtdChartAsync,
                        salesMtdSkuAsync: salesMtdSkuChartAsync,
                        salesYtdAsync: salesYtdChartAsync,
                        salesYtdSkuAsync: salesYtdSkuChartAsync,
                        performanceSalesYtdAsync: performanceSalesYtdChartAsync,
                        productionMtdAsync: productionMtdChartAsync,
                        productionMtdSkuAsync: productionMtdSkuChartAsync,
                        productionYtdAsync: productionYtdChartAsync,
                        productionYtdSkuAsync: productionYtdSkuChartAsync,
                        performanceProductionYtdAsync:
                            performanceProductionYtdChartAsync,
                        salesMtdYear: _chartSalesMtdYear,
                        salesMtdMonth: _chartSalesMtdMonth,
                        salesMtdSkuYear: _chartSalesMtdSkuYear,
                        salesMtdSkuMonth: _chartSalesMtdSkuMonth,
                        salesYtdYear: _chartSalesYtdYear,
                        salesYtdMonthFrom: _chartSalesYtdMonthFrom,
                        salesYtdMonthTo: _chartSalesYtdMonthTo,
                        salesYtdSkuYear: _chartSalesYtdSkuYear,
                        salesYtdSkuMonthFrom: _chartSalesYtdSkuMonthFrom,
                        salesYtdSkuMonthTo: _chartSalesYtdSkuMonthTo,
                        productionMtdYear: _chartProductionMtdYear,
                        productionMtdMonth: _chartProductionMtdMonth,
                        productionMtdSkuYear: _chartProductionMtdSkuYear,
                        productionMtdSkuMonth: _chartProductionMtdSkuMonth,
                        productionYtdYear: _chartProductionYtdYear,
                        productionYtdMonthFrom: _chartProductionYtdMonthFrom,
                        productionYtdMonthTo: _chartProductionYtdMonthTo,
                        productionYtdSkuYear: _chartProductionYtdSkuYear,
                        productionYtdSkuMonthFrom:
                            _chartProductionYtdSkuMonthFrom,
                        productionYtdSkuMonthTo: _chartProductionYtdSkuMonthTo,
                        performanceYtdYear: _chartPerformanceYtdYear,
                        performanceYtdMonthFrom: _chartPerformanceYtdMonthFrom,
                        performanceYtdMonthTo: _chartPerformanceYtdMonthTo,
                        onSalesMtdFilter: _showChartSalesMtdFilter,
                        onSalesMtdSkuFilter: _showChartSalesMtdSkuFilter,
                        onSalesYtdFilter: _showChartSalesYtdFilter,
                        onSalesYtdSkuFilter: _showChartSalesYtdSkuFilter,
                        onProductionMtdFilter: _showChartProductionMtdFilter,
                        onProductionMtdSkuFilter:
                            _showChartProductionMtdSkuFilter,
                        onProductionYtdFilter: _showChartProductionYtdFilter,
                        onProductionYtdSkuFilter:
                            _showChartProductionYtdSkuFilter,
                        onPerformanceFilter: _showChartPerformanceYtdFilter,
                        onFallbackDate: _onFallbackDate,
                        onRetrySalesMtd: () => _retrySalesMtd(forCharts: true),
                        onRetrySalesMtdSku: () =>
                            _retrySalesMtdSku(forCharts: true),
                        onRetrySalesYtd: () => _retrySalesYtd(forCharts: true),
                        onRetrySalesYtdSku: () =>
                            _retrySalesYtdSku(forCharts: true),
                        onRetryProductionMtd: () =>
                            _retryProductionMtd(forCharts: true),
                        onRetryProductionMtdSku: () =>
                            _retryProductionMtdSku(forCharts: true),
                        onRetryProductionYtd: () =>
                            _retryProductionYtd(forCharts: true),
                        onRetryProductionYtdSku: () =>
                            _retryProductionYtdSku(forCharts: true),
                        onRetryPerformanceSalesYtd: () =>
                            _retryPerformanceSalesYtd(forCharts: true),
                        onRetryPerformanceProductionYtd: () =>
                            _retryPerformanceProductionYtd(forCharts: true),
                      ),
                      salesMtdOverallSkuAsync: salesMtdOverallSkuAsync,
                      salesYtdOverallSkuAsync: salesYtdOverallSkuAsync,
                      productionMtdOverallSkuAsync:
                          productionMtdOverallSkuAsync,
                      productionYtdOverallSkuAsync:
                          productionYtdOverallSkuAsync,

                      onSalesYtdDetailMonthSelected:
                          _onSalesYtdDetailMonthSelected,
                      onProductionYtdDetailMonthSelected:
                          _onProductionYtdDetailMonthSelected,
                      onRetrySalesMtdOverallSkuDetails:
                          _retrySalesMtdOverallSkuDetails,
                      onRetrySalesYtdOverallSkuDetails:
                          _retrySalesYtdOverallSkuDetails,
                      onRetryProductionMtdOverallSkuDetails:
                          _retryProductionMtdOverallSkuDetails,
                      onRetryProductionYtdOverallSkuDetails:
                          _retryProductionYtdOverallSkuDetails,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
