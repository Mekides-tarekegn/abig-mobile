import '../../../config/app_config.dart';
import '../../../services/api_service.dart';

import '../models/sales_report_model.dart';

class SalesReportRepository {
  final ApiService api;

  SalesReportRepository(this.api);

  // MTD overall
  Future<SalesMtdModel> getMtd({int? year, int? month}) async {
    final response = await api.get(
      AppConfig.salesMtd,
      queryParameters: {
        if (year != null) 'year': year,
        if (month != null) 'month': month,
      },
    );

    return SalesMtdModel.fromJson(Map<String, dynamic>.from(response));
  }

  // MTD by SKU
  Future<SalesMtdSkuModel> getMtdBySku({int? year, int? month}) async {
    final response = await api.get(
      AppConfig.salesMtdBySku,
      queryParameters: {
        if (year != null) 'year': year,
        if (month != null) 'month': month,
      },
    );

    return SalesMtdSkuModel.fromJson(Map<String, dynamic>.from(response));
  }

  // YTD overall
  Future<SalesYtdModel> getYtd({
    int? year,
    int? monthFrom,
    int? monthTo,
  }) async {
    final response = await api.get(
      AppConfig.salesYtd,
      queryParameters: {
        if (year != null) 'year': year,
        if (monthFrom != null) 'month_from': monthFrom,
        if (monthTo != null) 'month_to': monthTo,
      },
    );

    return SalesYtdModel.fromJson(Map<String, dynamic>.from(response));
  }

  // YTD by SKU
  Future<SalesYtdSkuModel> getYtdBySku({
    int? year,
    int? monthFrom,
    int? monthTo,
  }) async {
    final response = await api.get(
      AppConfig.salesYtdBySku,
      queryParameters: {
        if (year != null) 'year': year,
        if (monthFrom != null) 'month_from': monthFrom,
        if (monthTo != null) 'month_to': monthTo,
      },
    );

    return SalesYtdSkuModel.fromJson(Map<String, dynamic>.from(response));
  }
}
