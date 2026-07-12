import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:huza/models/application.dart';
import 'package:huza/models/opportunity.dart';
import 'package:huza/providers/auth_providers.dart';
import 'package:huza/providers/opportunity_providers.dart';

final applicationRepositoryProvider = Provider<ApplicationRepository>(
  (ref) => ApplicationRepository(
    ref.watch(firestoreProvider),
    ref.watch(opportunityRepositoryProvider),
  ),
);

final myApplicationsProvider = StreamProvider<List<Application>>((ref) {
  final uid = ref.watch(authStateChangesProvider.select((s) => s.asData?.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(applicationRepositoryProvider).watchByStudent(uid);
});

final applicationsForOpportunityProvider =
    StreamProvider.family<List<Application>, String>((ref, opportunityId) {
  final uid = ref.watch(authStateChangesProvider.select((s) => s.asData?.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref
      .watch(applicationRepositoryProvider)
      .watchByOpportunityForOwner(opportunityId, uid);
});

final myApplicationForOpportunityProvider =
    StreamProvider.family<Application?, String>((ref, opportunityId) {
  final uid = ref.watch(authStateChangesProvider.select((s) => s.asData?.value?.uid));
  if (uid == null) return Stream.value(null);
  return ref
      .watch(applicationRepositoryProvider)
      .watchMyApplicationForOpportunity(uid, opportunityId);
});

class ApplicationRepository {
  ApplicationRepository(this._firestore, this._opportunityRepository);
  final FirebaseFirestore _firestore;
  final OpportunityRepository _opportunityRepository;

  CollectionReference<Map<String, dynamic>> get _col => _firestore.collection('applications');

  Future<void> apply({
    required Opportunity opportunity,
    required String studentUid,
    required String studentName,
    required String studentEmail,
    required String coverMessage,
    String? resumeUrl,
  }) async {
    final startupSnap =
        await _firestore.collection('startups').doc(opportunity.startupId).get();
    final startupOwnerUid = (startupSnap.data()?['ownerUid'] ?? '') as String;

    await _col.doc().set({
      'opportunityId': opportunity.id,
      'opportunityTitle': opportunity.title,
      'startupId': opportunity.startupId,
      'startupName': opportunity.startupName,
      'startupOwnerUid': startupOwnerUid,
      'studentUid': studentUid,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'coverMessage': coverMessage,
      'resumeUrl': ?resumeUrl,
      'status': ApplicationStatus.applied.value,
      'appliedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _opportunityRepository.incrementApplicationCount(opportunity.id);
  }

  Stream<List<Application>> watchByStudent(String uid) {
    return _col
        .where('studentUid', isEqualTo: uid)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Application.fromDoc).toList());
  }

  Stream<List<Application>> watchByOpportunityForOwner(
      String opportunityId, String ownerUid) {
    return _col
        .where('startupOwnerUid', isEqualTo: ownerUid)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map(Application.fromDoc)
            .where((a) => a.opportunityId == opportunityId)
            .toList());
  }

  Stream<Application?> watchMyApplicationForOpportunity(String uid, String opportunityId) {
    return _col
        .where('studentUid', isEqualTo: uid)
        .where('opportunityId', isEqualTo: opportunityId)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty ? null : Application.fromDoc(snap.docs.first));
  }

  Future<void> updateStatus(String applicationId, ApplicationStatus status) {
    return _col.doc(applicationId).update({
      'status': status.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
