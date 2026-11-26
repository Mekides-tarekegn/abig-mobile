class SalesMtdModel {
  final String? company;
  final String? series;
  final String? month;
  final String? dataAsOf;
  final String? dateFrom;
  final String? dateTo;
  final int days;
  final int daysElapsed;
  final List<Map<String, dynamic>> rows;

  SalesMtdModel({
    this.company,
    this.series,
    this.month,
    this.dataAsOf,
    this.dateFrom,
    this.dateTo,
    required this.days,
    required this.daysElapsed,
    required this.rows,
  });

  factory SalesMtdModel.fromJson(Map<String, dynamic> json) {
    return SalesMtdModel(
      company: json['company']?.toString(),
      series: json['series']?.toString(),
      month: json['month']?.toString(),
      dataAsOf: json['data_as_of']?.toString(),
      dateFrom: json['date_from']?.toString(),
      dateTo: json['date_to']?.toString(),
      days: (json['days'] as num?)?.toInt() ?? 0,
      daysElapsed: (json['days_elapsed'] as num?)?.toInt() ?? 0,
      rows: (json['rows'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
    );
  }
}

// MTD by SKU
class SalesMtdSkuModel {
  final String? company;
  final String? series;
  final String? month;
  final String? dataAsOf;
  final String? dateFrom;
  final String? dateTo;
  final int days;
  final int daysElapsed;
  final List<SalesSkuRow> rows;

  SalesMtdSkuModel({
    this.company,
    this.series,
    this.month,
    this.dataAsOf,
    this.dateFrom,
    this.dateTo,
    required this.days,
    required this.daysElapsed,
    required this.rows,
  });

  factory SalesMtdSkuModel.fromJson(Map<String, dynamic> json) {
    return SalesMtdSkuModel(
      company: json['company']?.toString(),
      series: json['series']?.toString(),
      month: json['month']?.toString(),
      dataAsOf: json['data_as_of']?.toString(),
      dateFrom: json['date_from']?.toString(),
      dateTo: json['date_to']?.toString(),
      days: (json['days'] as num?)?.toInt() ?? 0,
      daysElapsed: (json['days_elapsed'] as num?)?.toInt() ?? 0,
      rows: (json['rows'] as List? ?? [])
          .map((e) => SalesSkuRow.fromJson(e))
          .toList(),
    );
  }
}

// Shared SKU row model
class SalesSkuRow {
  final String sku;
  final String itemName;
  final double avgPcs;
  final double totalPcs;

  SalesSkuRow({
    required this.sku,
    required this.itemName,
    required this.avgPcs,
    required this.totalPcs,
  });

  factory SalesSkuRow.fromJson(Map<String, dynamic> json) {
    return SalesSkuRow(
      sku: json['sku']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      avgPcs: (json['avg_pcs'] as num?)?.toDouble() ?? 0,
      totalPcs: (json['total_pcs'] as num?)?.toDouble() ?? 0,
    );
  }
}

// YTD overall
class SalesYtdModel {
  final String? company;
  final String? series;
  final int year;
  final String? dataAsOf;
  final int monthFrom;
  final int monthTo;
  final int months;
  final int monthsElapsed;
  final List<SalesYtdRow> rows;

  SalesYtdModel({
    this.company,
    this.series,
    required this.year,
    this.dataAsOf,
    required this.monthFrom,
    required this.monthTo,
    required this.months,
    required this.monthsElapsed,
    required this.rows,
  });

  factory SalesYtdModel.fromJson(Map<String, dynamic> json) {
    return SalesYtdModel(
      company: json['company']?.toString(),
      series: json['series']?.toString(),
      year: (json['year'] as num?)?.toInt() ?? 0,
      dataAsOf: json['data_as_of']?.toString(),
      monthFrom: (json['month_from'] as num?)?.toInt() ?? 1,
      monthTo: (json['month_to'] as num?)?.toInt() ?? 12,
      months: (json['months'] as num?)?.toInt() ?? 0,
      monthsElapsed: (json['months_elapsed'] as num?)?.toInt() ?? 0,
      rows: (json['rows'] as List? ?? [])
          .map((e) => SalesYtdRow.fromJson(e))
          .toList(),
    );
  }
}

class SalesYtdRow {
  final String month;
  final double totalPacks;
  final double totalPcs;

  SalesYtdRow({
    required this.month,
    required this.totalPacks,
    required this.totalPcs,
  });

  factory SalesYtdRow.fromJson(Map<String, dynamic> json) {
    return SalesYtdRow(
      month: json['month']?.toString() ?? '',
      totalPacks: (json['total_packs'] as num?)?.toDouble() ?? 0,
      totalPcs: (json['total_pcs'] as num?)?.toDouble() ?? 0,
    );
  }
}

// YTD by SKU
class SalesYtdSkuModel {
  final String? company;
  final String? series;
  final int year;
  final String? dataAsOf;
  final int monthFrom;
  final int monthTo;
  final int months;
  final int monthsElapsed;
  final List<SalesSkuRow> rows;

  SalesYtdSkuModel({
    this.company,
    this.series,
    required this.year,
    this.dataAsOf,
    required this.monthFrom,
    required this.monthTo,
    required this.months,
    required this.monthsElapsed,
    required this.rows,
  });

  factory SalesYtdSkuModel.fromJson(Map<String, dynamic> json) {
    return SalesYtdSkuModel(
      company: json['company']?.toString(),
      series: json['series']?.toString(),
      year: (json['year'] as num?)?.toInt() ?? 0,
      dataAsOf: json['data_as_of']?.toString(),
      monthFrom: (json['month_from'] as num?)?.toInt() ?? 1,
      monthTo: (json['month_to'] as num?)?.toInt() ?? 12,
      months: (json['months'] as num?)?.toInt() ?? 0,
      monthsElapsed: (json['months_elapsed'] as num?)?.toInt() ?? 0,
      rows: (json['rows'] as List? ?? [])
          .map((e) => SalesSkuRow.fromJson(e))
          .toList(),
    );
  }
}
