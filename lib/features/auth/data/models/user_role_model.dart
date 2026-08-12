/// Enterprise User Roles for ZINGA PRODUCTS ERP.
enum UserRole {
  superAdmin('super_admin'),
  admin('admin'),
  manager('manager'),
  accountant('accountant'),
  inventoryManager('inventory_manager'),
  productionManager('production_manager'),
  salesManager('sales_manager'),
  cashier('cashier'),
  employee('employee'),
  customer('customer'),
  supplier('supplier'),
  distributor('distributor'),
  unknown('unknown');

  final String value;
  const UserRole(this.value);

  /// Convert JSON string to UserRole enum
  factory UserRole.fromJson(String json) {
    return values.firstWhere(
          (e) => e.value == json,
      orElse: () => UserRole.unknown,
    );
  }

  /// Convert UserRole enum to JSON string
  String toJson() => value;
}