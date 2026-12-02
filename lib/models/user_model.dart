class UserModel {
  final int? id;
  final String username;
  final String? fullName;
  final String? companyCode;
  final String? companyName;
  final String? role;
  final bool mustChangePassword;

  UserModel({
    this.id,
    required this.username,
    this.fullName,
    this.companyCode,
    this.companyName,
    this.role,
    this.mustChangePassword = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      username: json['username']?.toString() ?? '',
      fullName: json['full_name']?.toString(),
      companyCode: json['company_code']?.toString(),
      companyName: json['company_name']?.toString(),
      role: json['role']?.toString(),
      mustChangePassword: json['must_change_password'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'company_code': companyCode,
      'company_name': companyName,
      'role': role,
      'must_change_password': mustChangePassword,
    };
  }
}
