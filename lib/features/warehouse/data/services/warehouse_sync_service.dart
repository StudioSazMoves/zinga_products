import '../../domain/models/warehouse_model.dart';
import 'warehouse_firestore_service.dart';
import 'warehouse_storage_service.dart';

/// Enterprise Synchronization Service.
/// Manages Offline-Ready capabilities and Cloud-to-Local Syncs.
class WarehouseSyncService {
  // Variables වල තිබුණු '_' කෑල්ල අයින් කරලා Public කළා (final නිසා ආරක්ෂිතයි)
  final WarehouseFirestoreService firestoreService;
  final WarehouseStorageService storageService;

  // මෙතන අලුත් Dart Standard එකට අනුව 'this.' පාවිච්චි කරලා ගොඩක් කෙටි කළා 👇
  WarehouseSyncService({
    required this.firestoreService,
    required this.storageService,
  });

  /// Retrieves warehouses prioritizing Cloud data.
  /// Falls back to Local Cache if the device is Offline.
  Future<List<WarehouseModel>> getSyncedWarehouses() async {
    try {
      // 1. Attempt to fetch fresh data from Cloud Firestore
      final cloudWarehouses = await firestoreService.getAllWarehouses();

      // 2. Automatically cache it locally for future offline usage
      await storageService.cacheWarehouses(cloudWarehouses);

      return cloudWarehouses;
    } catch (e) {
      // 3. Fallback to local cache if network fails (Offline Ready)
      return storageService.getCachedWarehouses();
    }
  }

  /// Forces a manual background sync to update local cache from the cloud.
  Future<void> forceSyncCloudToLocal() async {
    try {
      final cloudWarehouses = await firestoreService.getAllWarehouses();
      await storageService.cacheWarehouses(cloudWarehouses);
    } catch (e) {
      // Fail silently for background sync processes
      // Can be integrated with an error logging service in the future
    }
  }
}