part of '../dashboard_screen.dart';

mixin _DashboardScreenActions on ConsumerState<DashboardScreen> {
  final DateTime _now = DateTime.now();
  late final DateTime _defaultDate = _now.isAfter(dashboardLastDataDate)
      ? dashboardLastDataDate
      : _now;
  final DashboardFallbackTracker _fallback = DashboardFallbackTracker();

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

  int _maxMonthForYear(int year) {
    return year == _defaultDate.year ? _defaultDate.month : 12;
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

  void _showSalesMtdFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showSalesMtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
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

  void _showSalesMtdSkuFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showSalesMtdSku(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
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

  void _showSalesYtdFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showSalesYtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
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

  void _showSalesYtdSkuFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showSalesYtdSku(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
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

  void _showPerformanceYtdFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showPerformanceYtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
      year: _performanceYtdYear,
      monthFrom: _performanceYtdMonthFrom,
      monthTo: _performanceYtdMonthTo,
      maxMonth: _maxMonthForYear(_performanceYtdYear),
      onApply: (values) {
        setState(() {
          _performanceYtdYear = values[0];
          _performanceYtdMonthFrom = values[1];
          _performanceYtdMonthTo = values[2];
          _resetFallback('performanceYtd');
        });
      },
    );
  }

  // =========================================================
  // PRODUCTION FILTERS
  // =========================================================

  void _showProductionMtdFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showProductionMtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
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

  void _showProductionMtdSkuFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showProductionMtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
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

  void _showProductionYtdFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showProductionYtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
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

  void _showProductionYtdSkuFilter(LayerLink anchorLink, Rect anchorRect) {
    DashboardFilterDialogs.showProductionYtd(
      context: context,
      anchorLink: anchorLink,
      anchorRect: anchorRect,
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
        case 'performanceYtd':
          _performanceYtdYear = year;
          _performanceYtdMonthTo = month;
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

  void _retryPerformanceSalesYtd() {
    _resetFallback('performanceYtd');
    ref.invalidate(
      salesYtdProvider(
        SalesYtdParams(
          year: _performanceYtdYear,
          monthFrom: _performanceYtdMonthFrom,
          monthTo: _performanceYtdMonthTo,
        ),
      ),
    );
  }

  void _retryPerformanceProductionYtd() {
    _resetFallback('performanceYtd');
    ref.invalidate(
      productionYtdProvider(
        YtdReportFilter(
          year: _performanceYtdYear,
          monthFrom: _performanceYtdMonthFrom,
          monthTo: _performanceYtdMonthTo,
        ),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================
}
