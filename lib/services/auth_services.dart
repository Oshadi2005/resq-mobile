// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Login method: verifies email only for now.
  /// Returns the `respondentId` if email exists, otherwise returns null.
  Future<String?> login(String email, String password) async {
    try {
      final querySnapshot = await _firestore
          .collection('respondents')
          .where('email', isEqualTo: email.trim())
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Password field not implemented yet, so we skip checking
        return querySnapshot.docs.first.id;
      } else {
        return null; // Email not found
      }
    } catch (e) {
      ("AuthService login error: $e");
      return null;
    }
  }

  /// Optional: logout
  Future<void> logout() async {
    // You can clear local session or tokens here if needed
  }
}
