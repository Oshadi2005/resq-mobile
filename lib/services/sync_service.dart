import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'offline_storage.dart';

class SyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final OfflineStorage _offlineStorage = OfflineStorage();

  /// Call this periodically or on app resume to sync pending reports
  Future<void> syncPendingReports() async {
    List<Map<String, dynamic>> pendingReports = await _offlineStorage.getPendingReports();

    for (var report in pendingReports) {
      try {
        String? photoUrl;
        if (report['photoPath'] != null && report['photoPath'].toString().isNotEmpty) {
          File photoFile = File(report['photoPath']);
          String fileName = 'reports/${report['id']}_${DateTime.now().millisecondsSinceEpoch}.jpg';
          UploadTask uploadTask = _storage.ref(fileName).putFile(photoFile);
          TaskSnapshot snapshot = await uploadTask;
          photoUrl = await snapshot.ref.getDownloadURL();
        }

        await _firestore.collection('incident_reports').doc(report['id'].toString()).set({
          'id': report['id'],
          'incidentType': report['incidentType'],
          'severity': report['severity'],
          'latitude': report['latitude'],
          'longitude': report['longitude'],
          'timestamp': report['timestamp'],
          'photoUrl': photoUrl ?? '',
          'numberOfPeople': report['numberOfPeople'],
          'supplyNeeds': {
            'Food': report['needsFood'] == 1,
            'Water': report['needsWater'] == 1,
            'Medicine': report['needsMedicine'] == 1,
            'Sanitary Napkins': report['needsSanitaryNapkins'] == 1,
          },
          'status': report['status'],
        });

        await _offlineStorage.markReportAsSynced(report['id']);
      } catch (e) {
        debugPrint('Failed to sync report ${report['id']}: $e');
      }
    }
  }
}
