// lib/core/offline/offline_queue_service.dart

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Offline Queue Manager and Auto-Sync Engine.
class OfflineQueueService {
  final FirebaseFirestore _firestore;
  bool _isSyncing = false;

  OfflineQueueService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Local memory queue simulation representing Hive/Isar offline transactional queue
  final List<Map<String, dynamic>> _localQueue = [];

  /// Enqueues a transaction locally when internet is offline.
  Future<void> enqueueOfflineAction({
    required String actionType,
    required String collectionName,
    required String documentId,
    required Map<String, dynamic> payload,
  }) async {
    final offlineTask = {
      'taskId': 'OFFLINE_${DateTime.now().millisecondsSinceEpoch}',
      'actionType': actionType, // 'SET', 'UPDATE', 'DELETE'
      'collectionName': collectionName,
      'documentId': documentId,
      'payload': payload,
      'timestamp': DateTime.now().toIso8601String(),
    };

    _localQueue.add(offlineTask);

    if (kDebugMode) {
      debugPrint('Offline task enqueued: ${offlineTask['taskId']} for collection: $collectionName');
    }
  }

  /// Automatically synchronizes local pending queue with Firebase Cloud when network is restored.
  Future<int> synchronizeWithCloud() async {
    if (_isSyncing || _localQueue.isEmpty) return 0;

    _isSyncing = true;
    int syncedCount = 0;

    try {
      final tasksToProcess = List<Map<String, dynamic>>.from(_localQueue);

      for (final task in tasksToProcess) {
        final collectionName = task['collectionName'] as String;
        final documentId = task['documentId'] as String;
        final payload = task['payload'] as Map<String, dynamic>;
        final actionType = task['actionType'] as String;

        final docRef = _firestore.collection(collectionName).doc(documentId);

        if (actionType == 'SET') {
          await docRef.set(payload, SetOptions(merge: true));
        } else if (actionType == 'UPDATE') {
          await docRef.update(payload);
        }

        // Remove from local queue after successful cloud sync
        _localQueue.remove(task);
        syncedCount++;

        if (kDebugMode) {
          debugPrint('Synced offline task: ${task['taskId']} to Firestore');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Cloud synchronization paused due to network instability: $e');
      }
    } finally {
      _isSyncing = false;
    }

    return syncedCount;
  }

  /// Returns current pending offline queue size.
  int get pendingQueueCount => _localQueue.length;
}