import 'user_role_model.dart';

class UserModel {
  final String userId;
  final String? employeeId;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? profileImage;
  final UserRole userRole;
  final String accountStatus;
  final String? department;
  final DateTime createdDate;
  final DateTime? lastLoginDate;
  final int loginCount;
  final String languagePreference;
  final String themePreference;

  const UserModel({
    required this.userId,
    this.employeeId,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.profileImage,
    required this.userRole,
    required this.accountStatus,
    this.department,
    required this.createdDate,
    this.lastLoginDate,
    this.loginCount = 0,
    this.languagePreference = 'en',
    this.themePreference = 'system',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] as String,
      employeeId: json['employeeId'] as String?,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      profileImage: json['profileImage'] as String?,
      userRole: UserRole.fromJson(json['userRole'] as String? ?? 'unknown'),
      accountStatus: json['accountStatus'] as String? ?? 'active',
      department: json['department'] as String?,
      createdDate: DateTime.parse(json['createdDate'] as String),
      lastLoginDate: json['lastLoginDate'] != null
          ? DateTime.parse(json['lastLoginDate'] as String)
          : null,
      loginCount: json['loginCount'] as int? ?? 0,
      languagePreference: json['languagePreference'] as String? ?? 'en',
      themePreference: json['themePreference'] as String? ?? 'system',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'employeeId': employeeId,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'profileImage': profileImage,
      'userRole': userRole.toJson(),
      'accountStatus': accountStatus,
      'department': department,
      'createdDate': createdDate.toIso8601String(),
      'lastLoginDate': lastLoginDate?.toIso8601String(),
      'loginCount': loginCount,
      'languagePreference': languagePreference,
      'themePreference': themePreference,
    };
  }

  UserModel copyWith({
    String? userId,
    String? employeeId,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? profileImage,
    UserRole? userRole,
    String? accountStatus,
    String? department,
    DateTime? createdDate,
    DateTime? lastLoginDate,
    int? loginCount,
    String? languagePreference,
    String? themePreference,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      employeeId: employeeId ?? this.employeeId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImage: profileImage ?? this.profileImage,
      userRole: userRole ?? this.userRole,
      accountStatus: accountStatus ?? this.accountStatus,
      department: department ?? this.department,
      createdDate: createdDate ?? this.createdDate,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      loginCount: loginCount ?? this.loginCount,
      languagePreference: languagePreference ?? this.languagePreference,
      themePreference: themePreference ?? this.themePreference,
    );
  }
}