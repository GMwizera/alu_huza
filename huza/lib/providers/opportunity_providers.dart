import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:huza/models/opportunity.dart';
import 'package:huza/providers/auth_providers.dart';

final opportunityRepositoryProvider = Provider<OpportunityRepository>(
  (ref) => OpportunityRepository(ref.watch(firestoreProvider)),
);

final feedFilterProvider =
    NotifierProvider<FeedFilterNotifier, OpportunityFilters>(FeedFilterNotifier.new);

final opportunitiesFeedProvider = StreamProvider<List<Opportunity>>((ref) {
  return ref.watch(opportunityRepositoryProvider).watchFeed();
});

final filteredOpportunitiesProvider = StreamProvider<List<Opportunity>>((ref) {
  final filters = ref.watch(feedFilterProvider);
  return ref.watch(opportunityRepositoryProvider).watchFeed(filters: filters);
});

final opportunityByIdProvider = StreamProvider.family<Opportunity?, String>((ref, id) {
  return ref.watch(opportunityRepositoryProvider).watchById(id);
});

final myStartupOpportunitiesProvider =
    StreamProvider.family<List<Opportunity>, String>((ref, startupId) {
  return ref.watch(opportunityRepositoryProvider).watchByStartup(startupId);
});

class FeedFilterNotifier extends Notifier<OpportunityFilters> {
  @override
  OpportunityFilters build() => const OpportunityFilters();

  void update(OpportunityFilters filters) => state = filters;
}

class OpportunityRepository {
  OpportunityRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col => _firestore.collection('opportunities');

  Stream<List<Opportunity>> watchFeed({OpportunityFilters? filters, int limit = 50}) {
    Query<Map<String, dynamic>> q = _col.where('isActive', isEqualTo: true);
    if (filters?.category != null) {
      q = q.where('category', isEqualTo: filters!.category);
    }
    if (filters?.commitment != null) {
      q = q.where('commitment', isEqualTo: filters!.commitment);
    }
    if (filters?.location != null) {
      q = q.where('location', isEqualTo: filters!.location);
    }
    q = q.orderBy('postedAt', descending: true).limit(limit);

    return q.snapshots().map((snap) {
      final list = snap.docs.map(Opportunity.fromDoc).toList();
      final query = filters?.query?.trim().toLowerCase();
      if (query == null || query.isEmpty) return list;
      return list.where((o) {
        final haystack =
            '${o.title} ${o.description} ${o.startupName} ${o.skills.join(' ')}'.toLowerCase();
        return haystack.contains(query);
      }).toList();
    });
  }

  Stream<Opportunity?> watchById(String id) {
    return _col.doc(id).snapshots().map((snap) => snap.exists ? Opportunity.fromDoc(snap) : null);
  }

  Stream<List<Opportunity>> watchByStartup(String startupId) {
    return _col
        .where('startupId', isEqualTo: startupId)
        .orderBy('postedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Opportunity.fromDoc).toList());
  }

  Future<void> create({
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    required String commitment,
    required String location,
    required String startupId,
    required String startupName,
    String? hoursPerWeek,
  }) async {
    await _col.doc().set({
      'title': title,
      'description': description,
      'category': category,
      'skills': skills,
      'commitment': commitment,
      'hoursPerWeek': ?hoursPerWeek,
      'location': location,
      'startupId': startupId,
      'startupName': startupName,
      'isActive': true,
      'applicationCount': 0,
      'postedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> incrementApplicationCount(String opportunityId) {
    return _col.doc(opportunityId).update({
      'applicationCount': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
