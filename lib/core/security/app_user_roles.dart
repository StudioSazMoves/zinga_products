/// Enterprise User Roles for ZINGA PRODUCTS ERP.
/// Defines all hierarchical and operational roles in the system.
enum AppUserRole {
  superAdmin('Super Admin', 100),
  admin('Admin', 90),
  manager('Manager', 80),
  accountant('Accountant', 70),
  inventoryManager('Inventory Manager', 60),
  productionManager('Production Manager', 60),
  salesManager('Sales Manager', 60),
  cashier('Cashier', 50),
  employee('Employee', 40),
  customer('Customer', 10),
  supplier('Supplier', 20),
  distributor('Distributor', 30),
  unknown('Unknown', 0);

  final String displayName;
  final int accessLevel; // Higher number = Higher authority

  const AppUserRole(this.displayName, this.accessLevel);

  /// Factory to parse role from API string safely
  factory AppUserRole.fromString(String roleString) {
    return AppUserRole.values.firstWhere(
          (role) => role.name.toLowerCase() == roleString.toLowerCase(),
      orElse: () => AppUserRole.unknown,
    );
  }

  /// Checks if the current role has equal or higher authority than the target role
  bool hasAuthorityOver(AppUserRole targetRole) {
    return accessLevel >= targetRole.accessLevel;
  }
}