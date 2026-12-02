import '../config/app_config.dart';
import '../core/database/app_database.dart';
import '../models/production_report_models.dart';
import '../services/api_service.dart';
import '../core/sync/cache_key_builder.dart';

class ProductionReportRepository {
  final ApiService _api;
  final AppDatabase _database;
  final String? _accountScope;

  ProductionReportRepository(this._api, this._database, this._accountScope);

  // 1. MTD Production
  Future<MtdProductionReport> getMtd({required int year, required int month}) {
    final filters = {'year': year, 'month': month};

    return _fetch(
      report: 'mtd',
      filters: filters,
      request: () =>
          _api.get(AppConfig.productionMtd, queryParameters: filters),
      parse: MtdProductionReport.fromJson,
    );
  }

  // 2. MTD Production By SKU
  Future<MtdProductionSkuReport> getMtdBySku({
    required int year,
    required int month,
  }) {
    final filters = {'year': year, 'month': month};

    return _fetch(
      report: 'mtd_by_sku',
      filters: filters,
      request: () =>
          _api.get(AppConfig.productionMtdBySku, queryParameters: filters),
      parse: MtdProductionSkuReport.fromJson,
    );
  }

  // 3. YTD Production
  Future<YtdProductionReport> getYtd({
    required int year,
    required int monthFrom,
    required int monthTo,
  }) {
    final filters = {'year': year, 'monthFrom': monthFrom, 'monthTo': monthTo};

    return _fetch(
      report: 'ytd',
      filters: filters,
      request: () => _api.get(
        AppConfig.productionYtd,
        queryParameters: {
          'year': year,
          'month_from': monthFrom,
          'month_to': monthTo,
        },
      ),
      parse: YtdProductionReport.fromJson,
    );
  }

  // 4. YTD Production By SKU
  Future<YtdProductionSkuReport> getYtdBySku({
    required int year,
    required int monthFrom,
    required int monthTo,
  }) {
    final filters = {'year': year, 'monthFrom': monthFrom, 'monthTo': monthTo};

    return _fetch(
      report: 'ytd_by_sku',
      filters: filters,
      request: () => _api.get(
        AppConfig.productionYtdBySku,
        queryParameters: {
          'year': year,
          'month_from': monthFrom,
          'month_to': monthTo,
        },
      ),
      parse: YtdProductionSkuReport.fromJson,
    );
  }

  // Shared online/offline logic for all Production reports.
  Future<T> _fetch<T>({
    required String report,
    required Map<String, Object?> filters,
    required Future<dynamic> Function() request,
    required T Function(Map<String, dynamic>) parse,
  }) async {
    final cacheKey = _accountScope == null
        ? null
        : CacheKeyBuilder.build(
            accountScope: _accountScope!,
            module: 'production',
            report: report,
            filters: filters,
          );

    late Map<String, dynamic> json;
    late T result;

    try {
      final response = await request();
      json = _asJson(response);
      result = parse(json);
    } catch (_) {
      if (cacheKey != null) {
        try {
          final cached = await _database.getCachedReport(cacheKey);

          if (cached != null) {
            return parse(cached);
          }
        } catch (_) {
          // Preserve the original API/parsing error.
        }
      }

      rethrow;
    }

    // Save only after the API response has been parsed successfully.
    if (cacheKey != null) {
      try {
        await _database.saveReport(cacheKey: cacheKey, data: json);
      } catch (_) {
        // A local storage problem must not discard fresh API data.
      }
    }

    return result;
  }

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
