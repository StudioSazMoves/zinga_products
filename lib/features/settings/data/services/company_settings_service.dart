// lib/features/settings/data/services/company_settings_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/company_profile_model.dart';

/// Enterprise Company Settings Service managing global ERP profile configurations.
class CompanySettingsService {
  final FirebaseFirestore _firestore;

  CompanySettingsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Retrieves enterprise company profile and settings.
  Future<CompanyProfileModel?> getCompanyProfile() async {
    try {
      final doc = await _firestore.collection('settings').doc('company_profile').get(
        const GetOptions(source: Source.serverAndCache),
      );

      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return CompanyProfileModel.fromJson(doc.data()!);
    } on FirebaseException catch (e) {
      throw Exception('Failed to fetch company profile: ${e.message}');
    }
  }

  /// Updates enterprise company profile and settings.
  Future<void> updateCompanyProfile(CompanyProfileModel profile) async {
    try {
      await _firestore.collection('settings').doc('company_profile').set(
        profile.toJson(),
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      throw Exception('Failed to update company profile: ${e.message}');
    }
  }
}