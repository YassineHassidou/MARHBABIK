class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String password;
  final int? age;
  final String? cn;
  final String role;
  final String? phone;
  final String? category;
  final String? businessName;
  final String? profilePhoto;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    this.age,
    this.cn,
    required this.role,
    this.phone,
    this.category,
    this.businessName,
    this.profilePhoto,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'password': password,
    'age': age,
    'cn': cn,
    'role': role,
    'phone': phone,
    'category_chip.dart': category,
    'businessName': businessName,
    'profilePhoto': profilePhoto,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    fullName: json['fullName'],
    email: json['email'],
    password: json['password'],
    age: json['age'],
    cn: json['cn'],
    role: json['role'],
    phone: json['phone'],
    category: json['category_chip.dart'],
    businessName: json['businessName'],
    profilePhoto: json['profilePhoto'],
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
  );

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? password,
    int? age,
    String? cn,
    String? role,
    String? phone,
    String? category,
    String? businessName,
    String? profilePhoto,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserModel(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    password: password ?? this.password,
    age: age ?? this.age,
    cn: cn ?? this.cn,
    role: role ?? this.role,
    phone: phone ?? this.phone,
    category: category ?? this.category,
    businessName: businessName ?? this.businessName,
    profilePhoto: profilePhoto ?? this.profilePhoto,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
