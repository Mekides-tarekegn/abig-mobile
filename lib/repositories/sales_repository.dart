import '../config/app_config.dart';
import '../core/database/app_database.dart';
import '../core/sync/cache_key_builder.dart';
import '../models/sales_report_model.dart';
import '../services/api_service.dart';

class SalesReportRepository {
  final ApiService api;
  final AppDatabase database;
  final String? accountScope;

  SalesReportRepository(this.api, this.database, this.accountScope);

  // MTD overall
  Future<SalesMtdModel> getMtd({int? year, int? month}) {
    final filters = <String, Object?>{'year': year, 'month': month};

    return _fetch(
      report: 'mtd',
      filters: filters,
      request: () => api.get(
        AppConfig.salesMtd,
        queryParameters: {'year': ?year, 'month': ?month},
      ),
      parse: SalesMtdModel.fromJson,
    );
  }

  // MTD by SKU
  Future<SalesMtdSkuModel> getMtdBySku({int? year, int? month}) {
    final filters = <String, Object?>{'year': year, 'month': month};

    return _fetch(
      report: 'mtd_by_sku',
      filters: filters,
      request: () => api.get(
        AppConfig.salesMtdBySku,
        queryParameters: {'year': ?year, 'month': ?month},
      ),
      parse: SalesMtdSkuModel.fromJson,
    );
  }

  // YTD overall
  Future<SalesYtdModel> getYtd({int? year, int? monthFrom, int? monthTo}) {
    final filters = <String, Object?>{
      'year': year,
      'monthFrom': monthFrom,
      'monthTo': monthTo,
    };

    return _fetch(
      report: 'ytd',
      filters: filters,
      request: () => api.get(
        AppConfig.salesYtd,
        queryParameters: {
          'year': ?year,
          'month_from': ?monthFrom,
          'month_to': ?monthTo,
        },
      ),
      parse: SalesYtdModel.fromJson,
    );
  }

  // YTD by SKU
  Future<SalesYtdSkuModel> getYtdBySku({
    int? year,
    int? monthFrom,
    int? monthTo,
  }) {
    final filters = <String, Object?>{
      'year': year,
      'monthFrom': monthFrom,
      'monthTo': monthTo,
    };

    return _fetch(
      report: 'ytd_by_sku',
      filters: filters,
      request: () => api.get(
        AppConfig.salesYtdBySku,
        queryParameters: {
          'year': ?year,
          'month_from': ?monthFrom,
          'month_to': ?monthTo,
        },
      ),
      parse: SalesYtdSkuModel.fromJson,
    );
  }

  // Shared online/offline logic for all Sales reports.
  Future<T> _fetch<T>({
    required String report,
    required Map<String, Object?> filters,
    required Future<dynamic> Function() request,
    required T Function(Map<String, dynamic>) parse,
  }) async {
    final cacheKey = accountScope == null
        ? null
        : CacheKeyBuilder.build(
            accountScope: accountScope!,
            module: 'sales',
            report: report,
            filters: filters,
          );

    late Map<String, dynamic> json;
    late T result;

    try {
      final response = await request();

      if (response is! Map) {
        throw const FormatException('Invalid sales report response format.');
      }

      json = Map<String, dynamic>.from(response);
      result = parse(json);
    } catch (_) {
      if (cacheKey != null) {
        try {
          final cached = await database.getCachedReport(cacheKey);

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
        await database.saveReport(cacheKey: cacheKey, data: json);
      } catch (_) {
        // Keep the fresh API result even if local saving fails.
      }
    }

    return result;
  }
}
