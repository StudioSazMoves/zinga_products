// lib/features/customers/domain/engines/customer_crm_service.dart

import '../models/customer_model.dart';
import '../models/customer_status.dart';
import '../models/customer_purchase_summary.dart';
import '../repositories/customer_repository.dart';
import 'customer_search_engine.dart';
import 'customer_filter_engine.dart';
import 'customer_sort_engine.dart';

/// Master CRM Service Orchestrator.
/// Combines Search, Filter, Sort, and AI readiness into single pipelines.
class CustomerCrmService {
  const CustomerCrmService._();

  /// Processes a raw list of customers through the entire query pipeline.
  /// Used by Riverpod Providers to compute the final UI state.
  static List<CustomerModel> processQueryPipeline({
    required List<CustomerModel> source,
    String query = '',
    String? customerType,
    String? customerGroup,
    List<CustomerStatus>? statuses,
    CustomerSortField sortBy = CustomerSortField.dateCreated,
    CustomerSortOrder sortOrder = CustomerSortOrder.descending,
  }) {
    // 1. Instant Text Search
    final searched = CustomerSearchEngine.search(source, query);

    // 2. Advanced Categorical Filters
    final filtered = CustomerFilterEngine.applyFilters(
      source: searched,
      customerType: customerType,
      customerGroup: customerGroup,
      statuses: statuses,
    );

    // 3. Dynamic Sorting
    return CustomerSortEngine.sort(
      source: filtered,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );
  }

  /// Purchase History Search: Identifies High-Value VIP targets across the CRM.
  static List<CustomerModel> findHighValueTargets({
    required List<CustomerModel> customers,
    required List<CustomerPurchaseSummary> purchaseSummaries,
    double minSpentThreshold = 50000.0,
  }) {
    // Extract IDs of customers who exceed the spending threshold
    final highValueIds = purchaseSummaries
        .where((summary) => summary.totalSpent >= minSpentThreshold)
        .map((summary) => summary.customerId)
        .toSet();

    // Return the full CRM profiles of those customers
    return customers.where((c) => highValueIds.contains(c.customerId)).toList();
  }

  /// AI Ready: Formats structured CRM data into NLP-friendly context.
  /// Can be directly fed into LLMs (like Gemini/GPT) for sentiment analysis or chat features.
  static String generateAiContext(CustomerModel customer, CustomerPurchaseSummary? summary) {
    final buffer = StringBuffer();

    buffer.writeln('--- ZINGA CRM: Customer AI Context ---');
    buffer.writeln('Name: ${customer.fullName}');
    buffer.writeln('Code: ${customer.customerCode}');
    buffer.writeln('Type: ${customer.customerType} | Group: ${customer.customerGroup}');
    buffer.writeln('Status: ${customer.status.name.toUpperCase()}');
    buffer.writeln('Credit Limit: Rs. ${customer.creditLimit}');

    if (summary != null) {
      buffer.writeln('Lifetime Value (LTV): Rs. ${summary.totalSpent}');
      buffer.writeln('Total Orders: ${summary.totalOrders}');
      buffer.writeln('Average Order Value: Rs. ${summary.averageOrderValue}');
      if (summary.favoriteCategory != null) {
        buffer.writeln('Favorite Product Category: ${summary.favoriteCategory}');
      }
    }

    buffer.writeln('--------------------------------------');
    return buffer.toString();
  }
}