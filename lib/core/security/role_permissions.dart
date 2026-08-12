import 'app_user_roles.dart';
import 'module_permissions.dart';

/// Enterprise Role-Permission Mapping Configuration.
/// Strictly defines what each role can do across the system.
class RolePermissionsConfig {
  RolePermissionsConfig._(); // Private constructor to prevent instantiation

  /// Universal full access actions
  static const Set<PermissionAction> _fullAccess = {
    PermissionAction.read,
    PermissionAction.create,
    PermissionAction.update,
    PermissionAction.delete,
    PermissionAction.approve,
    PermissionAction.export,
  };

  /// Main mapping dictionary
  static final Map<AppUserRole, List<ModulePermission>> _permissionsMap = {
    // ---------------------------------------------------------
    // SUPER ADMIN - Has access to absolutely everything
    // ---------------------------------------------------------
    AppUserRole.superAdmin: AppModule.values
        .map((module) => ModulePermission(module: module, allowedActions: _fullAccess))
        .toList(),

    // ---------------------------------------------------------
    // CASHIER - Highly restricted, POS specific access
    // ---------------------------------------------------------
    AppUserRole.cashier: const [
      ModulePermission(
        module: AppModule.dashboard,
        allowedActions: {PermissionAction.read},
      ),
      ModulePermission(
        module: AppModule.posBilling,
        allowedActions: {PermissionAction.read, PermissionAction.create, PermissionAction.update}, // Cannot delete bills
      ),
      ModulePermission(
        module: AppModule.products,
        allowedActions: {PermissionAction.read}, // Only view products for billing
      ),
      ModulePermission(
        module: AppModule.customers,
        allowedActions: {PermissionAction.read, PermissionAction.create}, // Can add new loyalty customers
      ),
    ],

    // ---------------------------------------------------------
    // INVENTORY MANAGER - Warehouse & Stock operations
    // ---------------------------------------------------------
    AppUserRole.inventoryManager: const [
      ModulePermission(module: AppModule.dashboard, allowedActions: {PermissionAction.read}),
      ModulePermission(module: AppModule.inventory, allowedActions: _fullAccess),
      ModulePermission(module: AppModule.products, allowedActions: _fullAccess),
      ModulePermission(module: AppModule.categories, allowedActions: _fullAccess),
      ModulePermission(module: AppModule.suppliers, allowedActions: {PermissionAction.read, PermissionAction.create, PermissionAction.update}),
      ModulePermission(module: AppModule.reports, allowedActions: {PermissionAction.read, PermissionAction.export}),
    ],

    // TODO: Configure other roles as per business requirements
    // Example: Accountant gets Finance, Payments, Reports (Full Access)
  };

  /// Retrieves permissions safely for a given role
  static List<ModulePermission> getPermissionsForRole(AppUserRole role) {
    return _permissionsMap[role] ?? const [];
  }
}