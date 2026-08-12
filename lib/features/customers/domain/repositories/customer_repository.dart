// lib/features/customers/domain/repositories/customer_repository.dart

import '../models/customer_model.dart';
import '../models/customer_status.dart';

/// Defines the sort options available for customer queries.
enum CustomerSortField { name, dateCreated, creditLimit, loyaltyPoints }

// වෙනත් මොඩියුල සමග ගැටීම වළක්වා ගැනීමට නම 'CustomerSortOrder' ලෙස වෙනස් කරන ලදී.
enum CustomerSortOrder { ascending, descending }

/// Abstract contract for Enterprise Customer Data Operations.
abstract class CustomerRepository {

  /// Creates a new customer with audit trails.
  Future<CustomerModel> createCustomer(CustomerModel customer);

  /// Updates an existing customer.
  Future<CustomerModel> updateCustomer(CustomerModel customer);

  /// Soft deletes a customer (Changes status to inactive/suspended, keeps in DB).
  Future<void> deleteCustomer(String customerId, String deletedBy);

  /// Archives a customer who is no longer doing business.
  Future<void> archiveCustomer(String customerId, String archivedBy);

  /// Restores an archived or soft-deleted customer back to active.
  Future<void> restoreCustomer(String customerId, String restoredBy);

  /// Duplicates an existing customer profile for quick data entry (e.g., branches).
  Future<CustomerModel> duplicateCustomer(String customerId, String newCustomerCode, String createdBy);

  /// Retrieves a single customer by ID.
  Future<CustomerModel?> getCustomerById(String customerId);

  /// Advanced Search, Filter, Sort, and Pagination for CRM Dashboards.
  Future<List<CustomerModel>> getCustomers({
    String? searchQuery,
    String? customerType,
    String? customerGroup,
    List<CustomerStatus>? statuses,
    CustomerSortField sortBy = CustomerSortField.dateCreated,
    CustomerSortOrder sortOrder = CustomerSortOrder.descending,
    int limit = 50,
    int offset = 0,
  });

  /// Synchronizes local offline changes with the cloud DB.
  Future<void> syncOfflineData();
}