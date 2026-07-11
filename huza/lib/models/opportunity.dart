import 'package:cloud_firestore/cloud_firestore.dart';

class OpportunityCategory {
  OpportunityCategory._();

  static const String design = 'design';
  static const String engineering = 'engineering';
  static const String marketing = 'marketing';
  static const String data = 'data';
  static const String other = 'other';

  static const List<String> all = [design, engineering, marketing, data, other];

  static String label(String value) => switch (value) {
        design => 'Design',
        engineering => 'Engineering',
        marketing => 'Marketing',
        data => 'Data',
        _ => 'Other',
      };
}

class OpportunityCommitment {
  OpportunityCommitment._();
  static const String partTime = 'part-time';
  static const String fullTime = 'full-time';
  static const String projectBased = 'project-based';
  static const List<String> all = [partTime, fullTime, projectBased];

  static String label(String value) => switch (value) {
        partTime => 'Part-time',
        fullTime => 'Full-time',
        projectBased => 'Project-based',
        _ => value,
      };
}

class OpportunityLocation {
  OpportunityLocation._();
  static const String onCampus = 'on-campus';
  static const String remote = 'remote';
  static const String hybrid = 'hybrid';
  static const List<String> all = [onCampus, remote, hybrid];

  static String label(String value) => switch (value) {
        onCampus => 'On-campus',
        remote => 'Remote',
        hybrid => 'Hybrid',
        _ => value,
      };
}

class Opportunity {
  const Opportunity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.skills,
    required this.commitment,
    required this.location,
    required this.startupId,
    required this.startupName,
    required this.isActive,
    required this.applicationCount,
    this.hoursPerWeek,
    this.postedAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> skills;
  final String commitment;
  final String? hoursPerWeek;
  final String location;
  final String startupId;
  final String startupName;
  final bool isActive;
  final int applicationCount;
  final DateTime? postedAt;

  factory Opportunity.fromDoc(DocumentSnapshot<Map<String, dynamic>> snap) {
    final d = snap.data() ?? const {};
    return Opportunity(
      id: snap.id,
      title: (d['title'] ?? '') as String,
      description: (d['description'] ?? '') as String,
      category: (d['category'] ?? 'other') as String,
      skills: List<String>.from(d['skills'] as List? ?? const []),
      commitment: (d['commitment'] ?? 'part-time') as String,
      hoursPerWeek: d['hoursPerWeek'] as String?,
      location: (d['location'] ?? 'on-campus') as String,
      startupId: (d['startupId'] ?? '') as String,
      startupName: (d['startupName'] ?? '') as String,
      isActive: (d['isActive'] as bool?) ?? true,
      applicationCount: (d['applicationCount'] as int?) ?? 0,
      postedAt: (d['postedAt'] as Timestamp?)?.toDate(),
    );
  }
}

class OpportunityFilters {
  const OpportunityFilters({
    this.category,
    this.commitment,
    this.location,
    this.query,
  });
  final String? category;
  final String? commitment;
  final String? location;
  final String? query;

  bool get hasAnyFilter =>
      category != null ||
      commitment != null ||
      location != null ||
      (query != null && query!.isNotEmpty);

  OpportunityFilters copyWith({
    String? category,
    String? commitment,
    String? location,
    String? query,
    bool clearCategory = false,
    bool clearCommitment = false,
    bool clearLocation = false,
    bool clearQuery = false,
  }) {
    return OpportunityFilters(
      category: clearCategory ? null : (category ?? this.category),
      commitment: clearCommitment ? null : (commitment ?? this.commitment),
      location: clearLocation ? null : (location ?? this.location),
      query: clearQuery ? null : (query ?? this.query),
    );
  }
}
