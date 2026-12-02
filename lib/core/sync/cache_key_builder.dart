import '../../models/user_model.dart';

class CacheKeyBuilder {
  static String? accountScope(UserModel? user) {
    if (user == null) return null;

    final company = user.companyCode?.trim().toLowerCase() ?? '';
    final username = user.username.trim().toLowerCase();

    // Do not cache reports if the company or username is missing.
    if (company.isEmpty || username.isEmpty) {
      return null;
    }

    final identity = user.id != null
        ? 'id-${user.id}'
        : 'username-${Uri.encodeComponent(username)}';

    return 'company-${Uri.encodeComponent(company)}-$identity';
  }

  static String build({
    required String accountScope,
    required String module,
    required String report,
    required Map<String, Object?> filters,
  }) {
    final sortedKeys = filters.keys.toList()..sort();

    final filterKey = sortedKeys
        .map((key) {
          final value = Uri.encodeComponent(filters[key]?.toString() ?? 'null');

          return '$key=$value';
        })
        .join('&');

    return '$accountScope::$module::$report::$filterKey';
  }
}
