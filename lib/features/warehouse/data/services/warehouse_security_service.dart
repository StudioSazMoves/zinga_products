/// System Roles defined for ZINGA PRODUCTS Enterprise ERP.
enum SystemRole { admin, manager, viewer }

/// Enterprise Security Service for Warehouse Operations.
/// Enforces Role-Based Access Control (RBAC).
class WarehouseSecurityService {
  const WarehouseSecurityService();

  bool canCreateWarehouse(SystemRole role) {
    return role == SystemRole.admin;
  }

  bool canUpdateWarehouse(SystemRole role) {
    return role == SystemRole.admin || role == SystemRole.manager;
  }

  bool canDeleteWarehouse(SystemRole role) {
    return role == SystemRole.admin;
  }

  bool canArchiveWarehouse(SystemRole role) {
    return role == SystemRole.admin;
  }

  bool canViewWarehouse(SystemRole role) {
    // All authenticated internal users can view warehouses
    return true;
  }

  /// Helper function to actively block unauthorized actions.
  void enforceAccess(SystemRole currentRole, bool Function(SystemRole) permissionCheck) {
    if (!permissionCheck(currentRole)) {
      throw Exception('SECURITY_VIOLATION: Access Denied. Insufficient privileges.');
    }
  }
}