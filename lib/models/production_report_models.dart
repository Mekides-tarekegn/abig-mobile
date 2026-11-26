class ProductionDailyRow {
  final String date;
  final int totalPacks;
  final int totalPcs;

  const ProductionDailyRow({
    required this.date,
    required this.totalPacks,
    required this.totalPcs,
  });

  factory ProductionDailyRow.fromJson(Map<String, dynamic> json) {
    return ProductionDailyRow(
      date: json['date']?.toString() ?? '',
      totalPacks: _toInt(json['total_packs']),
      totalPcs: _toInt(json['total_pcs']),
    );
  }
}

class ProductionSkuRow {
  final String sku;
  final String itemName;
  final double avgPcs;
  final int totalPcs;

  const ProductionSkuRow({
    required this.sku,
    required this.itemName,
    required this.avgPcs,
    required this.totalPcs,
  });

  factory ProductionSkuRow.fromJson(Map<String, dynamic> json) {
    return ProductionSkuRow(
      sku: json['sku']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      avgPcs: _toDouble(json['avg_pcs']),
      totalPcs: _toInt(json['total_pcs']),
    );
  }
}

class ProductionMonthlyRow {
  final String month;
  final int totalPacks;
  final int totalPcs;

  const ProductionMonthlyRow({
    required this.month,
    required this.totalPacks,
    required this.totalPcs,
  });

  factory ProductionMonthlyRow.fromJson(Map<String, dynamic> json) {
    return ProductionMonthlyRow(
      month: json['month']?.toString() ?? '',
      totalPacks: _toInt(json['total_packs']),
      totalPcs: _toInt(json['total_pcs']),
    );
  }
}

// 1. MTD Production Report
class MtdProductionReport {
  final String company;
  final String series;
  final String month;
  final String dataAsOf;
  final String dateFrom;
  final String dateTo;
  final int days;
  final int daysElapsed;
  final List<ProductionDailyRow> rows;

  const MtdProductionReport({
    required this.company,
    required this.series,
    required this.month,
    required this.dataAsOf,
    required this.dateFrom,
    required this.dateTo,
    required this.days,
    required this.daysElapsed,
    required this.rows,
  });

  factory MtdProductionReport.fromJson(Map<String, dynamic> json) {
    return MtdProductionReport(
      company: json['company']?.toString() ?? '',
      series: json['series']?.toString() ?? '',
      month: json['month']?.toString() ?? '',
      dataAsOf: json['data_as_of']?.toString() ?? '',
      dateFrom: json['date_from']?.toString() ?? '',
      dateTo: json['date_to']?.toString() ?? '',
      days: _toInt(json['days']),
      daysElapsed: _toInt(json['days_elapsed']),
      rows: _mapRows(json['rows'], ProductionDailyRow.fromJson),
    );
  }
}

// 2. MTD Production By SKU
class MtdProductionSkuReport {
  final String company;
  final String series;
  final String month;
  final String dataAsOf;
  final String dateFrom;
  final String dateTo;
  final int days;
  final int daysElapsed;
  final List<ProductionSkuRow> rows;

  const MtdProductionSkuReport({
    required this.company,
    required this.series,
    required this.month,
    required this.dataAsOf,
    required this.dateFrom,
    required this.dateTo,
    required this.days,
    required this.daysElapsed,
    required this.rows,
  });

  factory MtdProductionSkuReport.fromJson(Map<String, dynamic> json) {
    return MtdProductionSkuReport(
      company: json['company']?.toString() ?? '',
      series: json['series']?.toString() ?? '',
      month: json['month']?.toString() ?? '',
      dataAsOf: json['data_as_of']?.toString() ?? '',
      dateFrom: json['date_from']?.toString() ?? '',
      dateTo: json['date_to']?.toString() ?? '',
      days: _toInt(json['days']),
      daysElapsed: _toInt(json['days_elapsed']),
      rows: _mapRows(json['rows'], ProductionSkuRow.fromJson),
    );
  }
}

// 3. YTD Production Report
class YtdProductionReport {
  final String company;
  final String series;
  final int year;
  final String dataAsOf;
  final int monthFrom;
  final int monthTo;
  final int months;
  final int monthsElapsed;
  final List<ProductionMonthlyRow> rows;

  const YtdProductionReport({
    required this.company,
    required this.series,
    required this.year,
    required this.dataAsOf,
    required this.monthFrom,
    required this.monthTo,
    required this.months,
    required this.monthsElapsed,
    required this.rows,
  });

  factory YtdProductionReport.fromJson(Map<String, dynamic> json) {
    return YtdProductionReport(
      company: json['company']?.toString() ?? '',
      series: json['series']?.toString() ?? '',
      year: _toInt(json['year']),
      dataAsOf: json['data_as_of']?.toString() ?? '',
      monthFrom: _toInt(json['month_from']),
      monthTo: _toInt(json['month_to']),
      months: _toInt(json['months']),
      monthsElapsed: _toInt(json['months_elapsed']),
      rows: _mapRows(json['rows'], ProductionMonthlyRow.fromJson),
    );
  }
}

// 4. YTD Production By SKU
class YtdProductionSkuReport {
  final String company;
  final String series;
  final int year;
  final String dataAsOf;
  final int monthFrom;
  final int monthTo;
  final int months;
  final int monthsElapsed;
  final List<ProductionSkuRow> rows;

  const YtdProductionSkuReport({
    required this.company,
    required this.series,
    required this.year,
    required this.dataAsOf,
    required this.monthFrom,
    required this.monthTo,
    required this.months,
    required this.monthsElapsed,
    required this.rows,
  });

  factory YtdProductionSkuReport.fromJson(Map<String, dynamic> json) {
    return YtdProductionSkuReport(
      company: json['company']?.toString() ?? '',
      series: json['series']?.toString() ?? '',
      year: _toInt(json['year']),
      dataAsOf: json['data_as_of']?.toString() ?? '',
      monthFrom: _toInt(json['month_from']),
      monthTo: _toInt(json['month_to']),
      months: _toInt(json['months']),
      monthsElapsed: _toInt(json['months_elapsed']),
      rows: _mapRows(json['rows'], ProductionSkuRow.fromJson),
    );
  }
}

// Helper functions

int _toInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}

List<T> _mapRows<T>(dynamic value, T Function(Map<String, dynamic>) fromJson) {
  if (value is! List) return <T>[];

  return value
      .whereType<Map>()
      .map((row) => fromJson(Map<String, dynamic>.from(row)))
      .toList();
}
