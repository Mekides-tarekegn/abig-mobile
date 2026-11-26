import '../config/app_config.dart';
import '../services/api_service.dart';
import '../models/production_report_models.dart';

class ProductionReportRepository {
  final ApiService _api;

  ProductionReportRepository(this._api);

  // 1. MTD Production
  Future<MtdProductionReport> getMtd({
    required int year,
    required int month,
  }) async {
    final response = await _api.get(
      AppConfig.productionMtd,
      queryParameters: {'year': year, 'month': month},
    );

    return MtdProductionReport.fromJson(_asJson(response));
  }

  // 2. MTD Production By SKU
  Future<MtdProductionSkuReport> getMtdBySku({
    required int year,
    required int month,
  }) async {
    final response = await _api.get(
      AppConfig.productionMtdBySku,
      queryParameters: {'year': year, 'month': month},
    );

    return MtdProductionSkuReport.fromJson(_asJson(response));
  }

  // 3. YTD Production
  Future<YtdProductionReport> getYtd({
    required int year,
    required int monthFrom,
    required int monthTo,
  }) async {
    final response = await _api.get(
      AppConfig.productionYtd,
      queryParameters: {
        'year': year,
        'month_from': monthFrom,
        'month_to': monthTo,
      },
    );

    return YtdProductionReport.fromJson(_asJson(response));
  }

  // 4. YTD Production By SKU
  Future<YtdProductionSkuReport> getYtdBySku({
    required int year,
    required int monthFrom,
    required int monthTo,
  }) async {
    final response = await _api.get(
      AppConfig.productionYtdBySku,
      queryParameters: {
        'year': year,
        'month_from': monthFrom,
        'month_to': monthTo,
      },
    );

    return YtdProductionSkuReport.fromJson(_asJson(response));
  }

  // Convert API response to JSON map
  Map<String, dynamic> _asJson(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response;
    }

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }

    throw const FormatException('Invalid production report response format.');
  }
}
