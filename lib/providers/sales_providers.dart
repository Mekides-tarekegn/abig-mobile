import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/sales_repository.dart';
import '../models/sales_report_model.dart';
import 'api_service_provider.dart';
import 'auth_provider.dart';
import 'database_provider.dart';
import '../core/sync/cache_key_builder.dart';
import 'connectivity_provider.dart';

// API dependency
final salesApiProvider = apiServiceProvider;
// Repository dependency
final salesReportRepositoryProvider = Provider<SalesReportRepository>((ref) {
  final api = ref.watch(salesApiProvider);
  final database = ref.watch(appDatabaseProvider);

  final authState = ref.watch(authProvider);
  final user = authState.asData?.value;

  final accountScope = CacheKeyBuilder.accountScope(user);

  return SalesReportRepository(api, database, accountScope);
});

// MTD parameters
class SalesMtdParams {
  final int? year;
  final int? month;

  const SalesMtdParams({this.year, this.month});

  @override
  bool operator ==(Object other) =>
      other is SalesMtdParams && year == other.year && month == other.month;

  @override
  int get hashCode => Object.hash(year, month);
}

// YTD parameters
class SalesYtdParams {
  final int? year;
  final int? monthFrom;
  final int? monthTo;

  const SalesYtdParams({this.year, this.monthFrom, this.monthTo});

  @override
  bool operator ==(Object other) =>
      other is SalesYtdParams &&
      year == other.year &&
      monthFrom == other.monthFrom &&
      monthTo == other.monthTo;

  @override
  int get hashCode => Object.hash(year, monthFrom, monthTo);
}

// MTD overall
final salesMtdProvider = FutureProvider.family<SalesMtdModel, SalesMtdParams>((
  ref,
  params,
) {
  ref.watch(connectivityProvider);
  return ref
      .watch(salesReportRepositoryProvider)
      .getMtd(year: params.year, month: params.month);
});

// MTD by SKU
final salesMtdSkuProvider =
    FutureProvider.family<SalesMtdSkuModel, SalesMtdParams>((ref, params) {
      ref.watch(connectivityProvider);
      return ref
          .watch(salesReportRepositoryProvider)
          .getMtdBySku(year: params.year, month: params.month);
    });

// YTD overall
final salesYtdProvider = FutureProvider.family<SalesYtdModel, SalesYtdParams>((
  ref,
  params,
) {
  ref.watch(connectivityProvider);
  return ref
      .watch(salesReportRepositoryProvider)
      .getYtd(
        year: params.year,
        monthFrom: params.monthFrom,
        monthTo: params.monthTo,
      );
});

// YTD by SKU
final salesYtdSkuProvider =
    FutureProvider.family<SalesYtdSkuModel, SalesYtdParams>((ref, params) {
      ref.watch(connectivityProvider);
      return ref
          .watch(salesReportRepositoryProvider)
          .getYtdBySku(
            year: params.year,
            monthFrom: params.monthFrom,
            monthTo: params.monthTo,
          );
    });
