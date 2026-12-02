import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_service_provider.dart';

import '../models/production_report_models.dart';
import '../repositories/production_report_repository.dart';
import 'auth_provider.dart';
import 'database_provider.dart';
import '../core/sync/cache_key_builder.dart';
import 'connectivity_provider.dart';

// ============================================
// REPOSITORY PROVIDER
// ============================================

final productionReportRepositoryProvider = Provider<ProductionReportRepository>(
  (ref) {
    final api = ref.watch(apiServiceProvider);
    final database = ref.watch(appDatabaseProvider);

    final authState = ref.watch(authProvider);
    final user = authState.asData?.value;
    final accountScope = CacheKeyBuilder.accountScope(user);

    return ProductionReportRepository(api, database, accountScope);
  },
);
// ============================================
// MTD FILTER
// ============================================

class MtdReportFilter {
  final int year;
  final int month;

  const MtdReportFilter({required this.year, required this.month});

  @override
  bool operator ==(Object other) {
    return other is MtdReportFilter &&
        other.year == year &&
        other.month == month;
  }

  @override
  int get hashCode => Object.hash(year, month);
}

// ============================================
// YTD FILTER
// ============================================

class YtdReportFilter {
  final int year;
  final int monthFrom;
  final int monthTo;

  const YtdReportFilter({
    required this.year,
    required this.monthFrom,
    required this.monthTo,
  });

  @override
  bool operator ==(Object other) {
    return other is YtdReportFilter &&
        other.year == year &&
        other.monthFrom == monthFrom &&
        other.monthTo == monthTo;
  }

  @override
  int get hashCode => Object.hash(year, monthFrom, monthTo);
}

// ============================================
// 1. MTD PRODUCTION PROVIDER
// ============================================

final productionMtdProvider = FutureProvider.autoDispose
    .family<MtdProductionReport, MtdReportFilter>((ref, filter) async {
      ref.watch(connectivityProvider);

      final repository = ref.watch(productionReportRepositoryProvider);

      return repository.getMtd(year: filter.year, month: filter.month);
    });

// ============================================
// 2. MTD PRODUCTION BY SKU PROVIDER
// ============================================

final productionMtdBySkuProvider = FutureProvider.autoDispose
    .family<MtdProductionSkuReport, MtdReportFilter>((ref, filter) async {
      ref.watch(connectivityProvider);

      final repository = ref.watch(productionReportRepositoryProvider);

      return repository.getMtdBySku(year: filter.year, month: filter.month);
    });

// ============================================
// 3. YTD PRODUCTION PROVIDER
// ============================================

final productionYtdProvider = FutureProvider.autoDispose
    .family<YtdProductionReport, YtdReportFilter>((ref, filter) async {
      ref.watch(connectivityProvider);

      final repository = ref.watch(productionReportRepositoryProvider);

      return repository.getYtd(
        year: filter.year,
        monthFrom: filter.monthFrom,
        monthTo: filter.monthTo,
      );
    });

// ============================================
// 4. YTD PRODUCTION BY SKU PROVIDER
// ============================================

final productionYtdBySkuProvider = FutureProvider.autoDispose
    .family<YtdProductionSkuReport, YtdReportFilter>((ref, filter) async {
      ref.watch(connectivityProvider);

      final repository = ref.watch(productionReportRepositoryProvider);

      return repository.getYtdBySku(
        year: filter.year,
        monthFrom: filter.monthFrom,
        monthTo: filter.monthTo,
      );
    });
