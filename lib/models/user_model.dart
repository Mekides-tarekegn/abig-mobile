class UserModel {
  final int? id;
  final String username;
  final String? name;
  final String? role;
  final String? companyCode;

  UserModel({
    this.id,
    required this.username,
    this.name,
    this.role,
    this.companyCode,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : null,
      username: json['username']?.toString() ?? '',
      name: json['name']?.toString(),
      role: json['role']?.toString(),
      companyCode: json['company_code']?.toString(),
    );
  }
}
