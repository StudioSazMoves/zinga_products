/// Defines all modules available in the ERP System.
/// Future-ready: Add new modules here without breaking existing logic.
enum AppModule {
  dashboard,
  inventory,
  products,
  categories,
  manufacturing,
  orders,
  posBilling,
  customers,
  suppliers,
  payments,
  finance,
  reports,
  marketing,
  websiteManagement,
  aiManagement,
  settings,
}

/// Defines granular actions that can be performed within a module.
enum PermissionAction {
  read,     // View data
  create,   // Add new records
  update,   // Modify existing records
  delete,   // Remove records
  approve,  // Special permission for approvals/authorizations
  export,   // Export data (PDF, Excel)
}

/// Represents a specific permission set for a single module.
class ModulePermission {
  final AppModule module;
  final Set<PermissionAction> allowedActions;

  const ModulePermission({
    required this.module,
    this.allowedActions = const {PermissionAction.read},
  });

  bool can(PermissionAction action) => allowedActions.contains(action);
}