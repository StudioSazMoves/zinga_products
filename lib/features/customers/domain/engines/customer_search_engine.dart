// lib/features/customers/domain/engines/customer_search_engine.dart

import '../models/customer_model.dart';

/// Enterprise Search Engine for Customers.
/// Supports deep searching across multiple contact and business fields.
class CustomerSearchEngine {
  const CustomerSearchEngine._();

  /// Performs an instant, case-insensitive search on a list of customers.
  static List<CustomerModel> search(List<CustomerModel> source, String query) {
    if (query.trim().isEmpty) return source;

    final lowerQuery = query.toLowerCase().trim();

    return source.where((customer) {
      // 1. Core Identity Match
      final nameMatch = customer.fullName.toLowerCase().contains(lowerQuery);
      final codeMatch = customer.customerCode.toLowerCase().contains(lowerQuery);

      // 2. Business Entity Match
      final businessMatch = customer.businessName?.toLowerCase().contains(lowerQuery) ?? false;

      // 3. Deep Contact Match (Phone & WhatsApp)
      final phoneMatch = customer.contactInfo.primaryPhone.contains(lowerQuery) ||
          (customer.contactInfo.secondaryPhone?.contains(lowerQuery) ?? false) ||
          (customer.contactInfo.whatsappNumber?.contains(lowerQuery) ?? false);

      // 4. Email Match
      final emailMatch = customer.contactInfo.email.toLowerCase().contains(lowerQuery);

      return nameMatch || codeMatch || businessMatch || phoneMatch || emailMatch;
    }).toList();
  }

  /// AI Ready: Placeholder for future Semantic/Vector Search Integration.
  /// Can be hooked to Pinecone/Vertex AI for natural language queries.
  static Future<List<CustomerModel>> semanticSearch(List<CustomerModel> source, String aiPrompt) async {
    // Future Implementation: Convert aiPrompt to vector embeddings and match.
    // For now, fall back to robust text search.
    return search(source, aiPrompt);
  }
}