class AppConfig {
  static const String baseUrl = 'http://172.16.32.7:8000';

  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String changePassword = '/auth/change-password';

  static const String salesMtd = '/mobile/sales/mtd';
  static const String salesMtdBySku = '/mobile/sales/mtd-by-sku';
  static const String salesYtd = '/mobile/sales/ytd';
  static const String salesYtdBySku = '/mobile/sales/ytd-by-sku';

  static const String productionMtd = '/mobile/production/mtd';
  static const String productionMtdBySku = '/mobile/production/mtd-by-sku';
  static const String productionYtd = '/mobile/production/ytd';
  static const String productionYtdBySku = '/mobile/production/ytd-by-sku';

  static const String adminUsers = '/api/v1/admin/users';
  static const String adminCompanies = '/api/v1/admin/companies';
}
