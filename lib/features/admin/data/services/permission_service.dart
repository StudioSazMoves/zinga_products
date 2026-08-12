// lib/features/admin/data/services/permission_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/permission_model.dart';

/// Enterprise Role & User Permission Management Service.
class PermissionService {
  final FirebaseFirestore _firestore;

  PermissionService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Assigns or updates permission matrix for a specific user role.
  Future<void> updateRolePermissions({
    required String roleName,
    required List<PermissionModel> permissions,
    required String updatedBy,
  }) async {
    try {
      await _firestore.collection('roles_permissions').doc(roleName).set({
        'roleName': roleName,
        'permissions': permissions.map((p) => p.toJson()).toList(),
        'updatedBy': updatedBy,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to update role permissions: ${e.message}');
    }
  }

  /// Fetches permissions assigned to a role.
  Future<List<PermissionModel>> getRolePermissions(String roleName) async {
    try {
      final doc = await _firestore.collection('roles_permissions').doc(roleName).get();
      if (!doc.exists || doc.data() == null) {
        return [];
      }
      final list = doc.data()!['permissions'] as List<dynamic>? ?? [];
      return list.map((p) => PermissionModel.fromJson(p as Map<String, dynamic>)).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to fetch role permissions: ${e.message}');
    }
  }
}