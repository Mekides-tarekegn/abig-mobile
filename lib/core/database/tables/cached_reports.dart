import 'package:drift/drift.dart';

class CachedReports extends Table {
  // Unique identifier for each report and its filters.
  TextColumn get cacheKey => text()();

  // Original API response stored as JSON.
  TextColumn get payload => text()();

  // Date and time when the report was successfully synchronized.
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {cacheKey};
}
