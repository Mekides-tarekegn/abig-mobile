import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/cached_reports.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [CachedReports])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // ==========================================
  // SAVE OR UPDATE REPORT
  // ==========================================

  Future<void> saveReport({
    required String cacheKey,
    required Map<String, dynamic> data,
  }) async {
    await into(cachedReports).insertOnConflictUpdate(
      CachedReportsCompanion.insert(
        cacheKey: cacheKey,
        payload: jsonEncode(data),
        updatedAt: DateTime.now(),
      ),
    );
  }

  // ==========================================
  // GET CACHED REPORT
  // ==========================================

  Future<Map<String, dynamic>?> getCachedReport(String cacheKey) async {
    final result = await (select(
      cachedReports,
    )..where((table) => table.cacheKey.equals(cacheKey))).getSingleOrNull();

    if (result == null) return null;

    final decoded = jsonDecode(result.payload);

    if (decoded is! Map) {
      throw const FormatException('Invalid cached report format.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  // ==========================================
  // GET LAST UPDATE TIME
  // ==========================================

  Future<DateTime?> getLastUpdated(String cacheKey) async {
    final result = await (select(
      cachedReports,
    )..where((table) => table.cacheKey.equals(cacheKey))).getSingleOrNull();

    return result?.updatedAt;
  }

  // ==========================================
  // DELETE A SPECIFIC REPORT
  // ==========================================

  Future<void> deleteReport(String cacheKey) async {
    await (delete(
      cachedReports,
    )..where((table) => table.cacheKey.equals(cacheKey))).go();
  }
}

// ==========================================
// DATABASE CONNECTION
// ==========================================

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    return driftDatabase(name: 'abig_mobile_database');
  });
}
