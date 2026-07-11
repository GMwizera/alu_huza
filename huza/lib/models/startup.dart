import 'package:cloud_firestore/cloud_firestore.dart';

enum StartupStatus {
  pending,
  verified,
  rejected;

  static StartupStatus fromString(String? v) {
    return switch (v) {
      'verified' => StartupStatus.verified,
      'rejected' => StartupStatus.rejected,
      _ => StartupStatus.pending,
    };
  }

  String get value => name;

  String get label => switch (this) {
        StartupStatus.pending => 'Awaiting verification',
        StartupStatus.verified => 'Verified',
        StartupStatus.rejected => 'Rejected',
      };
}

class Startup {
  const Startup({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.category,
    required this.ownerUid,
    required this.status,
    this.logoUrl,
    this.website,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String tagline;
  final String description;
  final String category;
  final String ownerUid;
  final StartupStatus status;
  final String? logoUrl;
  final String? website;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isVerified => status == StartupStatus.verified;
  bool get isPending => status == StartupStatus.pending;

  factory Startup.fromDoc(DocumentSnapshot<Map<String, dynamic>> snap) {
    final d = snap.data() ?? const {};
    return Startup(
      id: snap.id,
      name: (d['name'] ?? '') as String,
      tagline: (d['tagline'] ?? '') as String,
      description: (d['description'] ?? '') as String,
      category: (d['category'] ?? 'other') as String,
      ownerUid: (d['ownerUid'] ?? '') as String,
      status: StartupStatus.fromString(d['status'] as String?),
      logoUrl: d['logoUrl'] as String?,
      website: d['website'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
