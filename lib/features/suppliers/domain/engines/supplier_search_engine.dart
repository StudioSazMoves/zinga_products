// lib/features/suppliers/domain/engines/supplier_search_engine.dart

import '../models/supplier_model.dart';

/// Enterprise Search Engine for Suppliers.
/// Supports high-performance instant searching across multiple fields.
class SupplierSearchEngine {
  const SupplierSearchEngine._();

  /// Performs an instant, case-insensitive search on a list of suppliers.
  static List<SupplierModel> search(List<SupplierModel> source, String query) {
    if (query.trim().isEmpty) return source;

    final lowerQuery = query.toLowerCase().trim();

    return source.where((supplier) {
      // 1. Core Identity & Company Match
      final nameMatch = supplier.supplierName.toLowerCase().contains(lowerQuery);
      final companyMatch = supplier.companyName.toLowerCase().contains(lowerQuery);
      final codeMatch = supplier.supplierCode.toLowerCase().contains(lowerQuery);

      // 2. Contact Match (Phone, Secondary Phone, WhatsApp)
      final phoneMatch = supplier.contactInfo.primaryPhone.contains(lowerQuery) ||
          (supplier.contactInfo.secondaryPhone?.contains(lowerQuery) ?? false) ||
          (supplier.contactInfo.whatsapp?.contains(lowerQuery) ?? false);

      // 3. Email & Website Match
      final emailMatch = supplier.contactInfo.email.toLowerCase().contains(lowerQuery);
      final websiteMatch = supplier.contactInfo.website?.toLowerCase().contains(lowerQuery) ?? false;

      return nameMatch || companyMatch || codeMatch || phoneMatch || emailMatch || websiteMatch;
    }).toList();
  }

  /// AI Ready: Placeholder for future Semantic/Vector Search Integration.
  static Future<List<SupplierModel>> semanticSearch(List<SupplierModel> source, String aiPrompt) async {
    // Future Implementation: Convert aiPrompt to vector embeddings and match.
    // Fallback to robust text search for now.
    return search(source, aiPrompt);
  }
}