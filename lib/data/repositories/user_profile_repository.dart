import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfileRepository {
  UserProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _inviteCodes =>
      _firestore.collection('inviteCodes');

  Future<void> createOrUpdateProfile({
    required User user,
    required String displayName,
  }) async {
    final userRef = _users.doc(user.uid);
    final existing = await userRef.get();

    if (existing.exists) {
      await userRef.set({
        'displayName': displayName,
        'email': user.email,
        'photoUrl': user.photoURL,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return;
    }

    final code = await _generateUniqueInviteCode(user.uid);

    await userRef.set({
      'uid': user.uid,
      'displayName': displayName,
      'email': user.email,
      'photoUrl': user.photoURL,
      'inviteCode': code,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> _generateUniqueInviteCode(String uid) async {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();

    for (var attempt = 0; attempt < 10; attempt++) {
      final code = List.generate(
        8,
        (_) => chars[random.nextInt(chars.length)],
      ).join();

      final codeRef = _inviteCodes.doc(code);

      final existing = await codeRef.get();

      if (!existing.exists) {
        await codeRef.set({
          'uid': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });

        return code;
      }
    }

    throw Exception('Could not generate a unique invite code.');
  }

  Future<Map<String, dynamic>?> getMyProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();
    return snapshot.data();
  }
}
