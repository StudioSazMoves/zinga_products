class SessionModel {
  final String sessionId;
  final String? deviceName;
  final String? deviceType;
  final String? browserName;
  final DateTime loginTime;
  final DateTime? logoutTime;
  final String sessionStatus;
  final String? loginLocation;

  const SessionModel({
    required this.sessionId,
    this.deviceName,
    this.deviceType,
    this.browserName,
    required this.loginTime,
    this.logoutTime,
    required this.sessionStatus,
    this.loginLocation,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      sessionId: json['sessionId'] as String,
      deviceName: json['deviceName'] as String?,
      deviceType: json['deviceType'] as String?,
      browserName: json['browserName'] as String?,
      loginTime: DateTime.parse(json['loginTime'] as String),
      logoutTime: json['logoutTime'] != null
          ? DateTime.parse(json['logoutTime'] as String)
          : null,
      sessionStatus: json['sessionStatus'] as String? ?? 'active',
      loginLocation: json['loginLocation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'deviceName': deviceName,
      'deviceType': deviceType,
      'browserName': browserName,
      'loginTime': loginTime.toIso8601String(),
      'logoutTime': logoutTime?.toIso8601String(),
      'sessionStatus': sessionStatus,
      'loginLocation': loginLocation,
    };
  }

  SessionModel copyWith({
    String? sessionId,
    String? deviceName,
    String? deviceType,
    String? browserName,
    DateTime? loginTime,
    DateTime? logoutTime,
    String? sessionStatus,
    String? loginLocation,
  }) {
    return SessionModel(
      sessionId: sessionId ?? this.sessionId,
      deviceName: deviceName ?? this.deviceName,
      deviceType: deviceType ?? this.deviceType,
      browserName: browserName ?? this.browserName,
      loginTime: loginTime ?? this.loginTime,
      logoutTime: logoutTime ?? this.logoutTime,
      sessionStatus: sessionStatus ?? this.sessionStatus,
      loginLocation: loginLocation ?? this.loginLocation,
    );
  }
}