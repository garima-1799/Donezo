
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
    String? displayName,
    String? bio,
  }) async {
    final userRef = _users.doc(user.uid);
    final existing = await userRef.get();
    final oldData = existing.data() ?? {};

    final cleanName = displayName?.trim().isNotEmpty == true
        ? displayName!.trim()
        : (oldData['displayName'] as String?) ??
        user.displayName ??
        user.email?.split('@').first ??
        'Donezo User';

    final cleanBio = bio?.trim() ?? (oldData['bio'] as String? ?? '');
    final photoUrl = user.photoURL ?? oldData['photoUrl'];

    final existingCode = oldData['inviteCode'] as String?;
    final inviteCode = existingCode ??
        await _generateUniqueInviteCode(user.uid, cleanName);

    await userRef.set({
      'uid': user.uid,
      'displayName': cleanName,
      'bio': cleanBio,
      'email': user.email,
      'photoUrl': photoUrl,
      'inviteCode': inviteCode,
      if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _inviteCodes.doc(inviteCode).set({
      'uid': user.uid,
      'displayName': cleanName,
      'photoUrl': photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateProfile({
    required User user,
    required String displayName,
    required String bio,
  }) async {
    final cleanName = displayName.trim();

    if (cleanName.isEmpty) {
      throw ArgumentError('Name cannot be empty.');
    }

    final userRef = _users.doc(user.uid);
    final snapshot = await userRef.get();
    final inviteCode = snapshot.data()?['inviteCode'] as String?;

    await userRef.set({
      'uid': user.uid,
      'displayName': cleanName,
      'bio': bio.trim(),
      'email': user.email,
      'photoUrl': user.photoURL,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (inviteCode != null) {
      await _inviteCodes.doc(inviteCode).set({
        'displayName': cleanName,
        'photoUrl': user.photoURL,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<String> _generateUniqueInviteCode(
      String uid,
      String displayName,
      ) async {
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
          'displayName': displayName,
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
