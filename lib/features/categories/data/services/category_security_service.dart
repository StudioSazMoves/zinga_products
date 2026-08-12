// category_security_service.dart

/// System Roles for ZINGA PRODUCTS Enterprise ERP.
enum SystemRole { admin, manager, inventoryController, cashier, viewer }

/// Enterprise Security Service for Category Management.
/// Enforces Role-Based Access Control (RBAC) and security rule validations.
class CategorySecurityService {
  const CategorySecurityService();

  bool canCreateCategory(SystemRole role) {
    return role == SystemRole.admin || role == SystemRole.manager;
  }

  bool canUpdateCategory(SystemRole role) {
    return role == SystemRole.admin || role == SystemRole.manager;
  }

  bool canDeleteCategory(SystemRole role) {
    return role == SystemRole.admin;
  }

  bool canManageSeoAndVisibility(SystemRole role) {
    return role == SystemRole.admin || role == SystemRole.manager;
  }

  bool canViewCategories(SystemRole role) {
    return true; // All authenticated users can view categories
  }

  /// Actively enforces access rules and throws security violations if unauthorized.
  void enforceAccess(SystemRole currentRole, bool Function(SystemRole) permissionCheck) {
    if (!permissionCheck(currentRole)) {
      throw Exception('SECURITY_VIOLATION: Access Denied. Insufficient privileges for category operation.');
    }
  }
}