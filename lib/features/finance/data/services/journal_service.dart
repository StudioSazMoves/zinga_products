// lib/features/finance/data/services/journal_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/domain/models/journal_entry_model.dart';

/// Enterprise Journal Service for managing balanced double-entry accounting journal vouchers.
class JournalService {
  final FirebaseFirestore _firestore;

  JournalService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Posts a verified balanced journal entry to the general ledger.
  Future<void> postJournalEntry(JournalEntryModel entry) async {
    if (!entry.isBalanced) {
      throw Exception('Journal entry is unbalanced. Total debits must equal total credits.');
    }

    try {
      await _firestore.collection('journal_entries').doc(entry.journalId).set(entry.toJson());
    } on FirebaseException catch (e) {
      throw Exception('Failed to post journal entry: ${e.message}');
    }
  }

  /// Retrieves journal entries by account ID or date range.
  Future<List<JournalEntryModel>> getJournalEntries() async {
    try {
      final snapshot = await _firestore
          .collection('journal_entries')
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => JournalEntryModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch journal entries: $e');
    }
  }
}