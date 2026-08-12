// lib/features/customers/domain/models/customer_constants.dart

/// Enterprise constants for ZINGA PRODUCTS Customer Management.
class CustomerConstants {
  const CustomerConstants._();

  // Customer Types
  static const String typeRetail = 'Retail';
  static const String typeWholesale = 'Wholesale';
  static const String typeDistributor = 'Distributor';
  static const String typeExport = 'Export';
  static const String typeCorporate = 'Corporate';

  // Customer Groups
  static const String groupGeneral = 'General';
  static const String groupVIP = 'VIP';
  static const String groupLoyaltyMember = 'Loyalty Member';

  // Genders
  static const String genderMale = 'Male';
  static const String genderFemale = 'Female';
  static const String genderOther = 'Other';
  static const String genderNotSpecified = 'Not Specified';

  // Address Types
  static const String addressTypeBilling = 'Billing';
  static const String addressTypeShipping = 'Shipping';
}