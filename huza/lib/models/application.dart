import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:huza/theme.dart';

enum ApplicationStatus {
  applied('applied'),
  underReview('under_review'),
  interview('interview'),
  accepted('accepted'),
  rejected('rejected');

  const ApplicationStatus(this.value);
  final String value;

  static ApplicationStatus fromString(String? v) {
    for (final s in ApplicationStatus.values) {
      if (s.value == v) return s;
    }
    return ApplicationStatus.applied;
  }

  String get label => switch (this) {
        ApplicationStatus.applied => 'Applied',
        ApplicationStatus.underReview => 'Under review',
        ApplicationStatus.interview => 'Interview',
        ApplicationStatus.accepted => 'Accepted',
        ApplicationStatus.rejected => 'Rejected',
      };

  Color get color => switch (this) {
        ApplicationStatus.applied => AppColors.info,
        ApplicationStatus.underReview => AppColors.warning,
        ApplicationStatus.interview => AppColors.primary,
        ApplicationStatus.accepted => AppColors.success,
        ApplicationStatus.rejected => AppColors.danger,
      };
}

class Application {
  const Application({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.startupId,
    required this.startupName,
    required this.startupOwnerUid,
    required this.studentUid,
    required this.studentName,
    required this.studentEmail,
    required this.coverMessage,
    required this.status,
    this.resumeUrl,
    this.appliedAt,
    this.updatedAt,
  });

  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String startupId;
  final String startupName;
  final String startupOwnerUid;
  final String studentUid;
  final String studentName;
  final String studentEmail;
  final String coverMessage;
  final String? resumeUrl;
  final ApplicationStatus status;
  final DateTime? appliedAt;
  final DateTime? updatedAt;

  factory Application.fromDoc(DocumentSnapshot<Map<String, dynamic>> snap) {
    final d = snap.data() ?? const {};
    return Application(
      id: snap.id,
      opportunityId: (d['opportunityId'] ?? '') as String,
      opportunityTitle: (d['opportunityTitle'] ?? '') as String,
      startupId: (d['startupId'] ?? '') as String,
      startupName: (d['startupName'] ?? '') as String,
      startupOwnerUid: (d['startupOwnerUid'] ?? '') as String,
      studentUid: (d['studentUid'] ?? '') as String,
      studentName: (d['studentName'] ?? '') as String,
      studentEmail: (d['studentEmail'] ?? '') as String,
      coverMessage: (d['coverMessage'] ?? '') as String,
      resumeUrl: d['resumeUrl'] as String?,
      status: ApplicationStatus.fromString(d['status'] as String?),
      appliedAt: (d['appliedAt'] as Timestamp?)?.toDate(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
