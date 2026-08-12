import 'user_model.dart';
import 'session_model.dart';

class LoginResponseModel {
  final bool success;
  final String message;
  final String? accessToken;
  final String? refreshToken;
  final UserModel? user;
  final SessionModel? session;

  const LoginResponseModel({
    required this.success,
    required this.message,
    this.accessToken,
    this.refreshToken,
    this.user,
    this.session,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      session: json['session'] != null
          ? SessionModel.fromJson(json['session'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'user': user?.toJson(),
      'session': session?.toJson(),
    };
  }

  LoginResponseModel copyWith({
    bool? success,
    String? message,
    String? accessToken,
    String? refreshToken,
    UserModel? user,
    SessionModel? session,
  }) {
    return LoginResponseModel(
      success: success ?? this.success,
      message: message ?? this.message,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      user: user ?? this.user,
      session: session ?? this.session,
    );
  }
}