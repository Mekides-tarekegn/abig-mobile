part of '../dashboard_screen.dart';

mixin _DashboardScreenActions on ConsumerState<DashboardScreen> {
  final DateTime _now = DateTime.now();
  late final DateTime _defaultDate = _now.isAfter(dashboardLastDataDate)
      ? dashboardLastDataDate
      : _now;
  final DashboardFallbackTracker _fallback = DashboardFallbackTracker();
  final LayerLink _globalDateFilterLink = LayerLink();
  final GlobalKey _globalDateButtonKey = GlobalKey();

  late int _globalYear = _defaultDate.year;
  late int _globalMonth = _defaultDate.month;

  static const List<String> _monthLabels = [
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

  late int _salesMtdYear = _defaultDate.year;
  late int _salesMtdMonth = _defaultDate.month;

  late int _salesMtdSkuYear = _defaultDate.year;
  late int _salesMtdSkuMonth = _defaultDate.month;

  late int _salesYtdYear = _defaultDate.year;
  late int _salesYtdMonthFrom = 1;
  late int _salesYtdMonthTo = _defaultDate.month;

  late int _salesYtdSkuYear = _defaultDate.year;
  late int _salesYtdSkuMonthFrom = 1;
  late int _salesYtdSkuMonthTo = _defaultDate.month;

  late int _salesYtdDetailYear = _defaultDate.year;
  late int _salesYtdDetailMonth = _defaultDate.month;

  late int _productionMtdYear = _defaultDate.year;
  late int _productionMtdMonth = _defaultDate.month;

  late int _productionMtdSkuYear = _defaultDate.year;
  late int _productionMtdSkuMonth = _defaultDate.month;

  late int _productionYtdYear = _defaultDate.year;
  late int _productionYtdMonthFrom = 1;
  late int _productionYtdMonthTo = _defaultDate.month;

  late int _productionYtdSkuYear = _defaultDate.year;
  late int _productionYtdSkuMonthFrom = 1;
  late int _productionYtdSkuMonthTo = _defaultDate.month;

  late int _productionYtdDetailYear = _defaultDate.year;
  late int _productionYtdDetailMonth = _defaultDate.month;

  late int _performanceYtdYear = _defaultDate.year;
  late int _performanceYtdMonthFrom = 1;
  late int _performanceYtdMonthTo = _defaultDate.month;

  late int _chartSalesMtdYear = _defaultDate.year;
  late int _chartSalesMtdMonth = _defaultDate.month;
  late int _chartSalesMtdSkuYear = _defaultDate.year;
  late int _chartSalesMtdSkuMonth = _defaultDate.month;
  late int _chartSalesYtdYear = _defaultDate.year;
  late int _chartSalesYtdMonthFrom = 1;
  late int _chartSalesYtdMonthTo = _defaultDate.month;
  late int _chartSalesYtdSkuYear = _defaultDate.year;
  late int _chartSalesYtdSkuMonthFrom = 1;
  late int _chartSalesYtdSkuMonthTo = _defaultDate.month;
  late int _chartProductionMtdYear = _defaultDate.year;
  late int _chartProductionMtdMonth = _defaultDate.month;
  late int _chartProductionMtdSkuYear = _defaultDate.year;
  late int _chartProductionMtdSkuMonth = _defaultDate.month;
  late int _chartProductionYtdYear = _defaultDate.year;
  late int _chartProductionYtdMonthFrom = 1;
  late int _chartProductionYtdMonthTo = _defaultDate.month;
  late int _chartProductionYtdSkuYear = _defaultDate.year;
  late int _chartProductionYtdSkuMonthFrom = 1;
  late int _chartProductionYtdSkuMonthTo = _defaultDate.month;
  late int _chartPerformanceYtdYear = _defaultDate.year;
  late int _chartPerformanceYtdMonthFrom = 1;
  late int _chartPerformanceYtdMonthTo = _defaultDate.month;

  int _maxMonthForYear(int year) {
    return year == _defaultDate.year ? _defaultDate.month : 12;
  }

  void _showGlobalDateFilter() {
    final buttonContext = _globalDateButtonKey.currentContext;
    if (buttonContext == null) return;
    final renderBox = buttonContext.findRenderObject();
    if (renderBox is! RenderBox) return;

    final anchorRect = renderBox.localToGlobal(Offset.zero) & renderBox.size;
    DashboardFilterDialogs.showGlobalDate(
      context: context,
      anchorLink: _globalDateFilterLink,
      anchorRect: anchorRect,
      year: _globalYear,
      month: _globalMonth,
      maxMonth: _maxMonthForYear(_globalYear),
      onApply: (values) {
        final year = values[0];
        final month = values[1];
        setState(() {
          _globalYear = year;
          _globalMonth = month;

          _salesMtdYear = year;
          _salesMtdMonth = month;
          _salesMtdSkuYear = year;
          _salesMtdSkuMonth = month;
          _salesYtdYear = year;
          _salesYtdMonthFrom = 1;
          _salesYtdMonthTo = month;
          _salesYtdSkuYear = year;
          _salesYtdSkuMonthFrom = 1;
          _salesYtdSkuMonthTo = month;
          _salesYtdDetailYear = year;
          _salesYtdDetailMonth = month;

          _productionMtdYear = year;
          _productionMtdMonth = month;
          _productionMtdSkuYear = year;
          _productionMtdSkuMonth = month;
          _productionYtdYear = year;
          _productionYtdMonthFrom = 1;
          _productionYtdMonthTo = month;
          _productionYtdSkuYear = year;
          _productionYtdSkuMonthFrom = 1;
          _productionYtdSkuMonthTo = month;
          _productionYtdDetailYear = year;
          _productionYtdDetailMonth = month;

          _performanceYtdYear = year;
          _performanceYtdMonthFrom = 1;
          _performanceYtdMonthTo = month;

          _chartSalesMtdYear = year;
          _chartSalesMtdMonth = month;
          _chartSalesMtdSkuYear = year;
          _chartSalesMtdSkuMonth = month;
          _chartSalesYtdYear = year;
          _chartSalesYtdMonthFrom = 1;
          _chartSalesYtdMonthTo = month;
          _chartSalesYtdSkuYear = year;
          _chartSalesYtdSkuMonthFrom = 1;
          _chartSalesYtdSkuMonthTo = month;

          _chartProductionMtdYear = year;
          _chartProductionMtdMonth = month;
          _chartProductionMtdSkuYear = year;
          _chartProductionMtdSkuMonth = month;
          _chartProductionYtdYear = year;
          _chartProductionYtdMonthFrom = 1;
          _chartProductionYtdMonthTo = month;
          _chartProductionYtdSkuYear = year;
          _chartProductionYtdSkuMonthFrom = 1;
          _chartProductionYtdSkuMonthTo = month;

          _chartPerformanceYtdYear = year;
          _chartPerformanceYtdMonthFrom = 1;
          _chartPerformanceYtdMonthTo = month;

          _fallback.resetAll();
        });
      },
    );
  }

  void _onSalesYtdDetailMonthSelected(int year, int month) {
    if (year <= 0 || month < 1 || month > 12) return;
    if (year == _salesYtdDetailYear && month == _salesYtdDetailMonth) return;

    setState(() {
      _salesYtdDetailYear = year;
      _salesYtdDetailMonth = month;
    });
  }

  void _onProductionYtdDetailMonthSelected(int year, int month) {
    if (year <= 0 || month < 1 || month > 12) return;
    if (year == _productionYtdDetailYear &&
        month == _productionYtdDetailMonth) {
      return;
    }

    setState(() {
      _productionYtdDetailYear = year;
      _productionYtdDetailMonth = month;
    });
  }

  void _resetFallback(String key) {
    _fallback.reset(key);
  }

  // =========================================================
  // SALES FILTERS
  // =========================================================

  void _showSalesMtdFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartSalesMtdYear : _salesMtdYear;
    final month = forCharts ? _chartSalesMtdMonth : _salesMtdMonth;
    DashboardFilterDialogs.showSalesMtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      year: year,
      month: month,
      maxMonth: _maxMonthForYear(year),
      onApply: (values) {
        setState(() {
          if (forCharts) {
            _chartSalesMtdYear = values[0];
            _chartSalesMtdMonth = values[1];
          } else {
            _salesMtdYear = values[0];
            _salesMtdMonth = values[1];
          }
          _resetFallback(forCharts ? 'salesMtdChart' : 'salesMtd');
        });
      },
    );
  }

  void _showChartSalesMtdFilter(LayerLink link, Rect rect) =>
      _showSalesMtdFilter(link, rect, forCharts: true);

  void _showSalesMtdSkuFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartSalesMtdSkuYear : _salesMtdSkuYear;
    final month = forCharts ? _chartSalesMtdSkuMonth : _salesMtdSkuMonth;
    DashboardFilterDialogs.showSalesMtdSku(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      year: year,
      month: month,
      maxMonth: _maxMonthForYear(year),
      onApply: (values) {
        setState(() {
          if (forCharts) {
            _chartSalesMtdSkuYear = values[0];
            _chartSalesMtdSkuMonth = values[1];
          } else {
            _salesMtdSkuYear = values[0];
            _salesMtdSkuMonth = values[1];
          }
          _resetFallback(forCharts ? 'salesMtdSkuChart' : 'salesMtdSku');
        });
      },
    );
  }

  void _showChartSalesMtdSkuFilter(LayerLink link, Rect rect) =>
      _showSalesMtdSkuFilter(link, rect, forCharts: true);

  void _showSalesYtdFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartSalesYtdYear : _salesYtdYear;
    final monthFrom = forCharts ? _chartSalesYtdMonthFrom : _salesYtdMonthFrom;
    final monthTo = forCharts ? _chartSalesYtdMonthTo : _salesYtdMonthTo;
    DashboardFilterDialogs.showSalesYtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      year: year,
      monthFrom: monthFrom,
      monthTo: monthTo,
      maxMonth: _maxMonthForYear(year),
      onApply: (values) {
        setState(() {
          if (forCharts) {
            _chartSalesYtdYear = values[0];
            _chartSalesYtdMonthFrom = values[1];
            _chartSalesYtdMonthTo = values[2];
          } else {
            _salesYtdYear = values[0];
            _salesYtdMonthFrom = values[1];
            _salesYtdMonthTo = values[2];
          }
          _resetFallback(forCharts ? 'salesYtdChart' : 'salesYtd');
        });
      },
    );
  }

  void _showChartSalesYtdFilter(LayerLink link, Rect rect) =>
      _showSalesYtdFilter(link, rect, forCharts: true);

  void _showSalesYtdSkuFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartSalesYtdSkuYear : _salesYtdSkuYear;
    final monthFrom = forCharts
        ? _chartSalesYtdSkuMonthFrom
        : _salesYtdSkuMonthFrom;
    final monthTo = forCharts ? _chartSalesYtdSkuMonthTo : _salesYtdSkuMonthTo;
    DashboardFilterDialogs.showSalesYtdSku(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      year: year,
      monthFrom: monthFrom,
      monthTo: monthTo,
      maxMonth: _maxMonthForYear(year),
      onApply: (values) {
        setState(() {
          if (forCharts) {
            _chartSalesYtdSkuYear = values[0];
            _chartSalesYtdSkuMonthFrom = values[1];
            _chartSalesYtdSkuMonthTo = values[2];
          } else {
            _salesYtdSkuYear = values[0];
            _salesYtdSkuMonthFrom = values[1];
            _salesYtdSkuMonthTo = values[2];
          }
          _resetFallback(forCharts ? 'salesYtdSkuChart' : 'salesYtdSku');
        });
      },
    );
  }

  void _showChartSalesYtdSkuFilter(LayerLink link, Rect rect) =>
      _showSalesYtdSkuFilter(link, rect, forCharts: true);

  void _showPerformanceYtdFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartPerformanceYtdYear : _performanceYtdYear;
    final monthFrom = forCharts
        ? _chartPerformanceYtdMonthFrom
        : _performanceYtdMonthFrom;
    final monthTo = forCharts
        ? _chartPerformanceYtdMonthTo
        : _performanceYtdMonthTo;
    DashboardFilterDialogs.showPerformanceYtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      year: year,
      monthFrom: monthFrom,
      monthTo: monthTo,
      maxMonth: _maxMonthForYear(year),
      onApply: (values) {
        setState(() {
          if (forCharts) {
            _chartPerformanceYtdYear = values[0];
            _chartPerformanceYtdMonthFrom = values[1];
            _chartPerformanceYtdMonthTo = values[2];
          } else {
            _performanceYtdYear = values[0];
            _performanceYtdMonthFrom = values[1];
            _performanceYtdMonthTo = values[2];
          }
          _resetFallback(forCharts ? 'performanceYtdChart' : 'performanceYtd');
        });
      },
    );
  }

  void _showChartPerformanceYtdFilter(LayerLink link, Rect rect) =>
      _showPerformanceYtdFilter(link, rect, forCharts: true);

  // =========================================================
  // PRODUCTION FILTERS
  // =========================================================

  void _showProductionMtdFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartProductionMtdYear : _productionMtdYear;
    final month = forCharts ? _chartProductionMtdMonth : _productionMtdMonth;
    DashboardFilterDialogs.showProductionMtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      title: 'Production MTD Filter',
      year: year,
      month: month,
      onYearChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionMtdYear = value;
          } else {
            _productionMtdYear = value;
          }
        });
      },
      onMonthChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionMtdMonth = value;
          } else {
            _productionMtdMonth = value;
          }
        });
      },
      onApply: () {
        setState(() {
          _resetFallback(forCharts ? 'productionMtdChart' : 'productionMtd');
        });
      },
    );
  }

  void _showChartProductionMtdFilter(LayerLink link, Rect rect) =>
      _showProductionMtdFilter(link, rect, forCharts: true);

  void _showProductionMtdSkuFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartProductionMtdSkuYear : _productionMtdSkuYear;
    final month = forCharts
        ? _chartProductionMtdSkuMonth
        : _productionMtdSkuMonth;
    DashboardFilterDialogs.showProductionMtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      title: 'Production MTD by SKU Filter',
      year: year,
      month: month,
      onYearChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionMtdSkuYear = value;
          } else {
            _productionMtdSkuYear = value;
          }
        });
      },
      onMonthChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionMtdSkuMonth = value;
          } else {
            _productionMtdSkuMonth = value;
          }
        });
      },
      onApply: () {
        setState(() {
          _resetFallback(
            forCharts ? 'productionMtdSkuChart' : 'productionMtdSku',
          );
        });
      },
    );
  }

  void _showChartProductionMtdSkuFilter(LayerLink link, Rect rect) =>
      _showProductionMtdSkuFilter(link, rect, forCharts: true);

  void _showProductionYtdFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartProductionYtdYear : _productionYtdYear;
    final monthFrom = forCharts
        ? _chartProductionYtdMonthFrom
        : _productionYtdMonthFrom;
    final monthTo = forCharts
        ? _chartProductionYtdMonthTo
        : _productionYtdMonthTo;
    DashboardFilterDialogs.showProductionYtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      title: 'Production YTD Filter',
      year: year,
      monthFrom: monthFrom,
      monthTo: monthTo,
      onYearChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionYtdYear = value;
          } else {
            _productionYtdYear = value;
          }
        });
      },
      onMonthFromChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionYtdMonthFrom = value;
          } else {
            _productionYtdMonthFrom = value;
          }
        });
      },
      onMonthToChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionYtdMonthTo = value;
          } else {
            _productionYtdMonthTo = value;
          }
        });
      },
      onApply: () {
        setState(() {
          _resetFallback(forCharts ? 'productionYtdChart' : 'productionYtd');
        });
      },
    );
  }

  void _showChartProductionYtdFilter(LayerLink link, Rect rect) =>
      _showProductionYtdFilter(link, rect, forCharts: true);

  void _showProductionYtdSkuFilter(
    LayerLink anchorLink,
    Rect anchorRect, {
    bool forCharts = false,
  }) {
    final year = forCharts ? _chartProductionYtdSkuYear : _productionYtdSkuYear;
    final monthFrom = forCharts
        ? _chartProductionYtdSkuMonthFrom
        : _productionYtdSkuMonthFrom;
    final monthTo = forCharts
        ? _chartProductionYtdSkuMonthTo
        : _productionYtdSkuMonthTo;
    DashboardFilterDialogs.showProductionYtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      title: 'Production YTD by SKU Filter',
      year: year,
      monthFrom: monthFrom,
      monthTo: monthTo,
      onYearChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionYtdSkuYear = value;
          } else {
            _productionYtdSkuYear = value;
          }
        });
      },
      onMonthFromChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionYtdSkuMonthFrom = value;
          } else {
            _productionYtdSkuMonthFrom = value;
          }
        });
      },
      onMonthToChanged: (value) {
        setState(() {
          if (forCharts) {
            _chartProductionYtdSkuMonthTo = value;
          } else {
            _productionYtdSkuMonthTo = value;
          }
        });
      },
      onApply: () {
        setState(() {
          _resetFallback(
            forCharts ? 'productionYtdSkuChart' : 'productionYtdSku',
          );
        });
      },
    );
  }

  void _showChartProductionYtdSkuFilter(LayerLink link, Rect rect) =>
      _showProductionYtdSkuFilter(link, rect, forCharts: true);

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
        case 'salesMtdChart':
          _chartSalesMtdYear = year;
          _chartSalesMtdMonth = month;
          break;
        case 'salesMtdSku':
          _salesMtdSkuYear = year;
          _salesMtdSkuMonth = month;
          break;
        case 'salesMtdSkuChart':
          _chartSalesMtdSkuYear = year;
          _chartSalesMtdSkuMonth = month;
          break;
        case 'salesYtd':
          _salesYtdYear = year;
          _salesYtdMonthTo = month;
          break;
        case 'salesYtdChart':
          _chartSalesYtdYear = year;
          _chartSalesYtdMonthTo = month;
          break;
        case 'salesYtdSku':
          _salesYtdSkuYear = year;
          _salesYtdSkuMonthTo = month;
          break;
        case 'salesYtdSkuChart':
          _chartSalesYtdSkuYear = year;
          _chartSalesYtdSkuMonthTo = month;
          break;
        case 'productionMtd':
          _productionMtdYear = year;
          _productionMtdMonth = month;
          break;
        case 'productionMtdChart':
          _chartProductionMtdYear = year;
          _chartProductionMtdMonth = month;
          break;
        case 'productionMtdSku':
          _productionMtdSkuYear = year;
          _productionMtdSkuMonth = month;
          break;
        case 'productionMtdSkuChart':
          _chartProductionMtdSkuYear = year;
          _chartProductionMtdSkuMonth = month;
          break;
        case 'productionYtd':
          _productionYtdYear = year;
          _productionYtdMonthTo = month;
          break;
        case 'productionYtdChart':
          _chartProductionYtdYear = year;
          _chartProductionYtdMonthTo = month;
          break;
        case 'productionYtdSku':
          _productionYtdSkuYear = year;
          _productionYtdSkuMonthTo = month;
          break;
        case 'productionYtdSkuChart':
          _chartProductionYtdSkuYear = year;
          _chartProductionYtdSkuMonthTo = month;
          break;
        case 'performanceYtd':
          _performanceYtdYear = year;
          _performanceYtdMonthTo = month;
          break;
        case 'performanceYtdChart':
          _chartPerformanceYtdYear = year;
          _chartPerformanceYtdMonthTo = month;
          break;
      }
    });
  }

  // =========================================================
  // RETRY ACTIONS
  // =========================================================

  void _retrySalesMtd({bool forCharts = false}) {
    final year = forCharts ? _chartSalesMtdYear : _salesMtdYear;
    final month = forCharts ? _chartSalesMtdMonth : _salesMtdMonth;
    _resetFallback(forCharts ? 'salesMtdChart' : 'salesMtd');
    ref.invalidate(salesMtdProvider(SalesMtdParams(year: year, month: month)));
  }

  void _retrySalesMtdSku({bool forCharts = false}) {
    final year = forCharts ? _chartSalesMtdSkuYear : _salesMtdSkuYear;
    final month = forCharts ? _chartSalesMtdSkuMonth : _salesMtdSkuMonth;
    _resetFallback(forCharts ? 'salesMtdSkuChart' : 'salesMtdSku');
    ref.invalidate(
      salesMtdSkuProvider(SalesMtdParams(year: year, month: month)),
    );
  }

  void _retrySalesMtdOverallSkuDetails() {
    ref.invalidate(
      salesMtdSkuProvider(
        SalesMtdParams(year: _salesMtdYear, month: _salesMtdMonth),
      ),
    );
  }

  void _retrySalesYtdOverallSkuDetails() {
    ref.invalidate(
      salesYtdSkuProvider(
        SalesYtdParams(
          year: _salesYtdDetailYear,
          monthFrom: _salesYtdDetailMonth,
          monthTo: _salesYtdDetailMonth,
        ),
      ),
    );
  }

  void _retrySalesYtd({bool forCharts = false}) {
    final year = forCharts ? _chartSalesYtdYear : _salesYtdYear;
    final monthFrom = forCharts ? _chartSalesYtdMonthFrom : _salesYtdMonthFrom;
    final monthTo = forCharts ? _chartSalesYtdMonthTo : _salesYtdMonthTo;
    _resetFallback(forCharts ? 'salesYtdChart' : 'salesYtd');
    ref.invalidate(
      salesYtdProvider(
        SalesYtdParams(year: year, monthFrom: monthFrom, monthTo: monthTo),
      ),
    );
  }

  void _retrySalesYtdSku({bool forCharts = false}) {
    final year = forCharts ? _chartSalesYtdSkuYear : _salesYtdSkuYear;
    final monthFrom = forCharts
        ? _chartSalesYtdSkuMonthFrom
        : _salesYtdSkuMonthFrom;
    final monthTo = forCharts ? _chartSalesYtdSkuMonthTo : _salesYtdSkuMonthTo;
    _resetFallback(forCharts ? 'salesYtdSkuChart' : 'salesYtdSku');
    ref.invalidate(
      salesYtdSkuProvider(
        SalesYtdParams(year: year, monthFrom: monthFrom, monthTo: monthTo),
      ),
    );
  }

  void _retryProductionMtd({bool forCharts = false}) {
    final year = forCharts ? _chartProductionMtdYear : _productionMtdYear;
    final month = forCharts ? _chartProductionMtdMonth : _productionMtdMonth;
    _resetFallback(forCharts ? 'productionMtdChart' : 'productionMtd');
    ref.invalidate(
      productionMtdProvider(MtdReportFilter(year: year, month: month)),
    );
  }

  void _retryProductionMtdSku({bool forCharts = false}) {
    final year = forCharts ? _chartProductionMtdSkuYear : _productionMtdSkuYear;
    final month = forCharts
        ? _chartProductionMtdSkuMonth
        : _productionMtdSkuMonth;
    _resetFallback(forCharts ? 'productionMtdSkuChart' : 'productionMtdSku');
    ref.invalidate(
      productionMtdBySkuProvider(MtdReportFilter(year: year, month: month)),
    );
  }

  void _retryProductionMtdOverallSkuDetails() {
    ref.invalidate(
      productionMtdBySkuProvider(
        MtdReportFilter(year: _productionMtdYear, month: _productionMtdMonth),
      ),
    );
  }

  void _retryProductionYtdOverallSkuDetails() {
    ref.invalidate(
      productionYtdBySkuProvider(
        YtdReportFilter(
          year: _productionYtdDetailYear,
          monthFrom: _productionYtdDetailMonth,
          monthTo: _productionYtdDetailMonth,
        ),
      ),
    );
  }

  void _retryProductionYtd({bool forCharts = false}) {
    final year = forCharts ? _chartProductionYtdYear : _productionYtdYear;
    final monthFrom = forCharts
        ? _chartProductionYtdMonthFrom
        : _productionYtdMonthFrom;
    final monthTo = forCharts
        ? _chartProductionYtdMonthTo
        : _productionYtdMonthTo;
    _resetFallback(forCharts ? 'productionYtdChart' : 'productionYtd');
    ref.invalidate(
      productionYtdProvider(
        YtdReportFilter(year: year, monthFrom: monthFrom, monthTo: monthTo),
      ),
    );
  }

  void _retryProductionYtdSku({bool forCharts = false}) {
    final year = forCharts ? _chartProductionYtdSkuYear : _productionYtdSkuYear;
    final monthFrom = forCharts
        ? _chartProductionYtdSkuMonthFrom
        : _productionYtdSkuMonthFrom;
    final monthTo = forCharts
        ? _chartProductionYtdSkuMonthTo
        : _productionYtdSkuMonthTo;
    _resetFallback(forCharts ? 'productionYtdSkuChart' : 'productionYtdSku');
    ref.invalidate(
      productionYtdBySkuProvider(
        YtdReportFilter(year: year, monthFrom: monthFrom, monthTo: monthTo),
      ),
    );
  }

  void _retryPerformanceSalesYtd({bool forCharts = false}) {
    final year = forCharts ? _chartPerformanceYtdYear : _performanceYtdYear;
    final monthFrom = forCharts
        ? _chartPerformanceYtdMonthFrom
        : _performanceYtdMonthFrom;
    final monthTo = forCharts
        ? _chartPerformanceYtdMonthTo
        : _performanceYtdMonthTo;
    _resetFallback(forCharts ? 'performanceYtdChart' : 'performanceYtd');
    ref.invalidate(
      salesYtdProvider(
        SalesYtdParams(year: year, monthFrom: monthFrom, monthTo: monthTo),
      ),
    );
  }

  void _retryPerformanceProductionYtd({bool forCharts = false}) {
    final year = forCharts ? _chartPerformanceYtdYear : _performanceYtdYear;
    final monthFrom = forCharts
        ? _chartPerformanceYtdMonthFrom
        : _performanceYtdMonthFrom;
    final monthTo = forCharts
        ? _chartPerformanceYtdMonthTo
        : _performanceYtdMonthTo;
    _resetFallback(forCharts ? 'performanceYtdChart' : 'performanceYtd');
    ref.invalidate(
      productionYtdProvider(
        YtdReportFilter(year: year, monthFrom: monthFrom, monthTo: monthTo),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================
}
