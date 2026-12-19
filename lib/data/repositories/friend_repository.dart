import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FriendRepository {
  FriendRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _inviteCodes =>
      _firestore.collection('inviteCodes');

  CollectionReference<Map<String, dynamic>> get _friendRequests =>
      _firestore.collection('friendRequests');

  CollectionReference<Map<String, dynamic>> get _friendships =>
      _firestore.collection('friendships');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchIncomingRequests(
    String uid,
  ) {
    return _friendRequests
        .where('toUid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchFriends(String uid) {
    return _friendships.where('memberUids', arrayContains: uid).snapshots();
  }

  Future<void> sendFriendRequest({
    required User currentUser,
    required String senderName,
    required String inviteCode,
  }) async {
    final code = inviteCode.trim().toUpperCase();
    if (code.isEmpty) {
      throw Exception('Enter a friend invite code.');
    }

    final codeSnapshot = await _inviteCodes.doc(code).get();
    if (!codeSnapshot.exists) {
      throw Exception('This invite code was not found.');
    }

    final codeData = codeSnapshot.data()!;
    final recipientUid = codeData['uid'] as String?;

    if (recipientUid == null || recipientUid.isEmpty) {
      throw Exception('This invite code is invalid.');
    }
    if (recipientUid == currentUser.uid) {
      throw Exception('You cannot add yourself as a friend.');
    }

    final recipientName =
        (codeData['displayName'] as String?)?.trim().isNotEmpty == true
        ? codeData['displayName'] as String
        : 'Donezo user';

    final pairId = _pairId(currentUser.uid, recipientUid);
    final existingFriendship = await _friendships.doc(pairId).get();
    if (existingFriendship.exists) {
      throw Exception('You are already paired with this user.');
    }

    final existingRequest = await _friendRequests
        .where('fromUid', isEqualTo: currentUser.uid)
        .where('toUid', isEqualTo: recipientUid)
        .where('status', isEqualTo: 'pending')
        .limit(1)
        .get();

    if (existingRequest.docs.isNotEmpty) {
      throw Exception('You have already sent a friend request.');
    }

    await _friendRequests.add({
      'fromUid': currentUser.uid,
      'fromName': senderName.trim().isEmpty ? 'Donezo user' : senderName.trim(),
      'fromEmail': currentUser.email,
      'fromPhotoUrl': currentUser.photoURL,
      'toUid': recipientUid,
      'toName': recipientName,
      'inviteCode': code,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> acceptFriendRequest({
    required String requestId,
    required User currentUser,
    required String currentUserName,
  }) async {
    final requestRef = _friendRequests.doc(requestId);
    final requestSnapshot = await requestRef.get();

    if (!requestSnapshot.exists) {
      throw Exception('This friend request no longer exists.');
    }

    final request = requestSnapshot.data()!;
    if (request['toUid'] != currentUser.uid || request['status'] != 'pending') {
      throw Exception('This friend request is no longer available.');
    }

    final senderUid = request['fromUid'] as String;
    final pairId = _pairId(currentUser.uid, senderUid);
    final friendshipRef = _friendships.doc(pairId);

    final batch = _firestore.batch();
    batch.set(friendshipRef, {
      'memberUids': [currentUser.uid, senderUid],
      'members': {
        currentUser.uid: {
          'uid': currentUser.uid,
          'displayName': currentUserName,
          'email': currentUser.email,
          'photoUrl': currentUser.photoURL,
        },
        senderUid: {
          'uid': senderUid,
          'displayName': request['fromName'] ?? 'Donezo user',
          'email': request['fromEmail'],
          'photoUrl': request['fromPhotoUrl'],
        },
      },
      'createdAt': FieldValue.serverTimestamp(),
      'createdFromRequestId': requestId,
    });
    batch.update(requestRef, {
      'status': 'accepted',
      'respondedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> declineFriendRequest({
    required String requestId,
    required String currentUid,
  }) async {
    final ref = _friendRequests.doc(requestId);
    final snapshot = await ref.get();

    if (!snapshot.exists ||
        snapshot.data()?['toUid'] != currentUid ||
        snapshot.data()?['status'] != 'pending') {
      throw Exception('This friend request is no longer available.');
    }

    await ref.update({
      'status': 'declined',
      'respondedAt': FieldValue.serverTimestamp(),
    });
  }

  String _pairId(String first, String second) {
    final ids = [first, second]..sort();
    return '${ids[0]}__${ids[1]}';
  }
}
