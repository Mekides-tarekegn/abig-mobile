import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_service.dart';
import '../models/production_report_models.dart';
import '../repositories/production_report_repository.dart';

// ============================================
// API SERVICE PROVIDER
// ============================================

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

// ============================================
// REPOSITORY PROVIDER
// ============================================

final productionReportRepositoryProvider = Provider<ProductionReportRepository>(
  (ref) {
    final api = ref.watch(apiServiceProvider);

    return ProductionReportRepository(api);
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
      final repository = ref.watch(productionReportRepositoryProvider);

      return repository.getMtd(year: filter.year, month: filter.month);
    });

// ============================================
// 2. MTD PRODUCTION BY SKU PROVIDER
// ============================================

final productionMtdBySkuProvider = FutureProvider.autoDispose
    .family<MtdProductionSkuReport, MtdReportFilter>((ref, filter) async {
      final repository = ref.watch(productionReportRepositoryProvider);

      return repository.getMtdBySku(year: filter.year, month: filter.month);
    });

// ============================================
// 3. YTD PRODUCTION PROVIDER
// ============================================

final productionYtdProvider = FutureProvider.autoDispose
    .family<YtdProductionReport, YtdReportFilter>((ref, filter) async {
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
      final repository = ref.watch(productionReportRepositoryProvider);

      return repository.getYtdBySku(
        year: filter.year,
        monthFrom: filter.monthFrom,
        monthTo: filter.monthTo,
      );
    });
