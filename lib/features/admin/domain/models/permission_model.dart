// lib/features/admin/domain/models/permission_model.dart

import 'package:equatable/equatable.dart';

/// Represents enterprise role and user permissions for system access control.
class PermissionModel extends Equatable {
  final String permissionId;
  final String permissionName;
  final String module; // e.g., Sales, Inventory, Finance, Production, Admin
  final String description;
  final bool isGranted;

  const PermissionModel({
    required this.permissionId,
    required this.permissionName,
    required this.module,
    required this.description,
    this.isGranted = false,
  });

  PermissionModel copyWith({
    String? permissionId,
    String? permissionName,
    String? module,
    String? description,
    bool? isGranted,
  }) {
    return PermissionModel(
      permissionId: permissionId ?? this.permissionId,
      permissionName: permissionName ?? this.permissionName,
      module: module ?? this.module,
      description: description ?? this.description,
      isGranted: isGranted ?? this.isGranted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'permissionId': permissionId,
      'permissionName': permissionName,
      'module': module,
      'description': description,
      'isGranted': isGranted,
    };
  }

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      permissionId: json['permissionId'] as String? ?? '',
      permissionName: json['permissionName'] as String? ?? '',
      module: json['module'] as String? ?? 'General',
      description: json['description'] as String? ?? '',
      isGranted: json['isGranted'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [permissionId, permissionName, module, description, isGranted];
}