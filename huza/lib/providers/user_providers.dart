import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:huza/providers/auth_providers.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(firestoreProvider)),
);

class UserRepository {
  UserRepository(this._firestore);
  final FirebaseFirestore _firestore;

  Future<void> toggleBookmark(String uid, String opportunityId, bool add) {
    return _firestore.collection('users').doc(uid).update({
      'bookmarks': add
          ? FieldValue.arrayUnion([opportunityId])
          : FieldValue.arrayRemove([opportunityId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
