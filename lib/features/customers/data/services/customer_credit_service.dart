// lib/features/customers/data/services/customer_credit_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/customer_credit_model.dart';
import '../../domain/models/credit_history_model.dart';
import '../../domain/models/loyalty_points_model.dart';
import '../../domain/exceptions/customer_exception.dart';

/// Enterprise Service for Customer Credit and Loyalty operations.
/// Utilizes Firestore Transactions to guarantee financial data integrity.
class CustomerCreditService {
  final FirebaseFirestore _firestore;

  CustomerCreditService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Retrieves the current credit details of a customer.
  Future<CustomerCreditModel?> getCreditDetails(String customerId) async {
    try {
      final doc = await _firestore.collection('customer_credit').doc(customerId).get();
      if (doc.exists && doc.data() != null) {
        return CustomerCreditModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw CustomerException('Failed to fetch credit details: $e');
    }
  }

  /// Atomically records a financial transaction and updates the outstanding balance.
  /// This prevents race conditions when multiple invoices/payments happen simultaneously.
  Future<void> recordCreditTransaction(CreditHistoryModel transaction) async {
    final creditRef = _firestore.collection('customer_credit').doc(transaction.customerId);
    final historyRef = _firestore
        .collection('customer_credit')
        .doc(transaction.customerId)
        .collection('history')
        .doc(transaction.transactionId);

    try {
      await _firestore.runTransaction((tx) async {
        final creditSnapshot = await tx.get(creditRef);

        double currentBalance = 0.0;
        if (creditSnapshot.exists && creditSnapshot.data() != null) {
          currentBalance = (creditSnapshot.data()!['outstandingBalance'] as num?)?.toDouble() ?? 0.0;
        }

        // Calculate new balance based on transaction type
        double newBalance = currentBalance;
        if (transaction.transactionType == CreditTransactionType.invoice) {
          newBalance += transaction.amount;
        } else if (transaction.transactionType == CreditTransactionType.payment ||
            transaction.transactionType == CreditTransactionType.refund) {
          newBalance -= transaction.amount;
        } else {
          // Adjustment logic can be added based on positive/negative amount
          newBalance += transaction.amount;
        }

        // Prepare updated credit model
        final updatedCredit = CustomerCreditModel(
          customerId: transaction.customerId,
          outstandingBalance: newBalance,
          creditLimit: creditSnapshot.exists ? (creditSnapshot.data()!['creditLimit'] as num?)?.toDouble() ?? 0.0 : 0.0,
          creditPeriodDays: creditSnapshot.exists ? (creditSnapshot.data()!['creditPeriodDays'] as int?) ?? 0 : 0,
          isCreditLocked: creditSnapshot.exists ? (creditSnapshot.data()!['isCreditLocked'] as bool?) ?? false : false,
          updatedDate: DateTime.now(),
        );

        // Commit both writes atomically
        tx.set(creditRef, updatedCredit.toJson(), SetOptions(merge: true));
        tx.set(historyRef, transaction.toJson());
      });
    } on FirebaseException catch (e) {
      throw CustomerException('Financial transaction failed: ${e.message}');
    }
  }

  /// Adjusts the credit limit for a customer.
  Future<void> updateCreditLimit(String customerId, double newLimit, int periodDays) async {
    try {
      await _firestore.collection('customer_credit').doc(customerId).set({
        'customerId': customerId,
        'creditLimit': newLimit,
        'creditPeriodDays': periodDays,
        'updatedDate': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw CustomerException('Failed to update credit limit: $e');
    }
  }

  /// Retrieves the loyalty points profile of a customer.
  Future<LoyaltyPointsModel?> getLoyaltyDetails(String customerId) async {
    try {
      final doc = await _firestore.collection('customer_loyalty').doc(customerId).get();
      if (doc.exists && doc.data() != null) {
        return LoyaltyPointsModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw CustomerException('Failed to fetch loyalty details: $e');
    }
  }

  /// Adds or redeems loyalty points (use negative points for redemption).
  Future<void> updateLoyaltyPoints(String customerId, double pointsToAdjust) async {
    final loyaltyRef = _firestore.collection('customer_loyalty').doc(customerId);

    try {
      await _firestore.runTransaction((tx) async {
        final snapshot = await tx.get(loyaltyRef);

        double currentPoints = 0.0;
        double lifetimePoints = 0.0;
        RewardLevel currentLevel = RewardLevel.standard;

        if (snapshot.exists && snapshot.data() != null) {
          final data = snapshot.data()!;
          currentPoints = (data['currentPoints'] as num?)?.toDouble() ?? 0.0;
          lifetimePoints = (data['lifetimePoints'] as num?)?.toDouble() ?? 0.0;

          final levelString = data['rewardLevel'] as String?;
          if (levelString != null) {
            currentLevel = RewardLevel.values.firstWhere(
                  (e) => e.name.toLowerCase() == levelString.toLowerCase(),
              orElse: () => RewardLevel.standard,
            );
          }
        }

        final newCurrentPoints = currentPoints + pointsToAdjust;
        final newLifetimePoints = pointsToAdjust > 0 ? lifetimePoints + pointsToAdjust : lifetimePoints;

        // Simple Tier Logic Evaluation based on Lifetime Points
        RewardLevel newLevel = currentLevel;
        if (newLifetimePoints >= 100000) {
          newLevel = RewardLevel.vip;
        } else if (newLifetimePoints >= 50000) {
          newLevel = RewardLevel.gold;
        } else if (newLifetimePoints >= 10000) {
          newLevel = RewardLevel.silver;
        } else if (newLifetimePoints >= 5000) {
          newLevel = RewardLevel.bronze;
        }

        final updatedLoyalty = LoyaltyPointsModel(
          customerId: customerId,
          currentPoints: newCurrentPoints < 0 ? 0 : newCurrentPoints,
          lifetimePoints: newLifetimePoints,
          rewardLevel: newLevel,
          updatedDate: DateTime.now(),
        );

        tx.set(loyaltyRef, updatedLoyalty.toJson(), SetOptions(merge: true));
      });
    } on FirebaseException catch (e) {
      throw CustomerException('Loyalty points update failed: ${e.message}');
    }
  }
}