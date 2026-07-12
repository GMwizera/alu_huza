import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:huza/models/startup.dart';
import 'package:huza/providers/auth_providers.dart';

final startupRepositoryProvider = Provider<StartupRepository>(
  (ref) => StartupRepository(ref.watch(firestoreProvider)),
);

final myStartupProvider = StreamProvider<Startup?>((ref) {
  final uid = ref.watch(authStateChangesProvider.select((s) => s.asData?.value?.uid));
  if (uid == null) return Stream.value(null);
  return ref.watch(startupRepositoryProvider).watchByOwner(uid);
});

final pendingStartupsProvider = StreamProvider<List<Startup>>((ref) {
  return ref.watch(startupRepositoryProvider).watchByStatus(StartupStatus.pending);
});

class StartupRepository {
  StartupRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col => _firestore.collection('startups');

  Future<Startup> create({
    required String name,
    required String tagline,
    required String description,
    required String category,
    required String ownerUid,
    String? website,
  }) async {
    final doc = _col.doc();
    await doc.set({
      'name': name,
      'tagline': tagline,
      'description': description,
      'category': category,
      'ownerUid': ownerUid,
      'status': StartupStatus.pending.name,
      'website': ?website,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return Startup(
      id: doc.id,
      name: name,
      tagline: tagline,
      description: description,
      category: category,
      ownerUid: ownerUid,
      status: StartupStatus.pending,
      website: website,
    );
  }

  Stream<Startup?> watchByOwner(String uid) {
    return _col
        .where('ownerUid', isEqualTo: uid)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty ? null : Startup.fromDoc(snap.docs.first));
  }

  Stream<List<Startup>> watchByStatus(StartupStatus status) {
    return _col
        .where('status', isEqualTo: status.name)
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map(Startup.fromDoc).toList());
  }

  Future<void> setStatus(String startupId, StartupStatus status) {
    return _col.doc(startupId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
