/// Enterprise Warehouse Module Constants
/// Contains system-wide constraints, default values, and validation limits
/// for the Warehouse architecture.
class WarehouseConstants {
  WarehouseConstants._(); // Prevent instantiation

  // String Length Constraints
  static const int maxWarehouseCodeLength = 20;
  static const int maxWarehouseNameLength = 100;
  static const int maxDescriptionLength = 500;
  static const int maxAddressLength = 255;
  static const int maxEmailLength = 100;
  static const int maxPhoneLength = 20;

  // Default Values
  static const String defaultCountry = 'Sri Lanka';
  static const double defaultCapacity = 0.0;

  // Validation Regex
  static const String emailRegex = r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+";
}