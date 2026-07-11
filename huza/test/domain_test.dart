import 'package:flutter_test/flutter_test.dart';
import 'package:huza/models/application.dart';
import 'package:huza/models/app_user.dart';
import 'package:huza/models/opportunity.dart';
import 'package:huza/models/startup.dart';

void main() {
  group('UserRole.fromString', () {
    test('parses each valid role', () {
      expect(UserRole.fromString('student'), UserRole.student);
      expect(UserRole.fromString('startup'), UserRole.startup);
      expect(UserRole.fromString('admin'), UserRole.admin);
    });
    test('returns null for unknown', () {
      expect(UserRole.fromString('other'), isNull);
      expect(UserRole.fromString(null), isNull);
    });
  });

  group('StartupStatus.fromString', () {
    test('parses known values', () {
      expect(StartupStatus.fromString('verified'), StartupStatus.verified);
      expect(StartupStatus.fromString('rejected'), StartupStatus.rejected);
    });
    test('falls back to pending for unknown', () {
      expect(StartupStatus.fromString(null), StartupStatus.pending);
      expect(StartupStatus.fromString('bogus'), StartupStatus.pending);
    });
  });

  group('ApplicationStatus.fromString', () {
    test('parses each status', () {
      expect(ApplicationStatus.fromString('applied'), ApplicationStatus.applied);
      expect(ApplicationStatus.fromString('under_review'), ApplicationStatus.underReview);
      expect(ApplicationStatus.fromString('interview'), ApplicationStatus.interview);
      expect(ApplicationStatus.fromString('accepted'), ApplicationStatus.accepted);
      expect(ApplicationStatus.fromString('rejected'), ApplicationStatus.rejected);
    });
    test('falls back to applied for unknown', () {
      expect(ApplicationStatus.fromString(null), ApplicationStatus.applied);
    });
    test('exposes human-friendly labels', () {
      expect(ApplicationStatus.underReview.label, 'Under review');
      expect(ApplicationStatus.accepted.label, 'Accepted');
    });
  });

  group('OpportunityFilters.copyWith', () {
    test('applies partial updates', () {
      const initial = OpportunityFilters(category: 'engineering');
      final updated = initial.copyWith(commitment: 'part-time');
      expect(updated.category, 'engineering');
      expect(updated.commitment, 'part-time');
      expect(updated.hasAnyFilter, isTrue);
    });

    test('clear flags override new values', () {
      const initial = OpportunityFilters(category: 'engineering', commitment: 'part-time');
      final cleared = initial.copyWith(clearCategory: true);
      expect(cleared.category, isNull);
      expect(cleared.commitment, 'part-time');
    });

    test('empty filter reports no active filters', () {
      const empty = OpportunityFilters();
      expect(empty.hasAnyFilter, isFalse);
    });

    test('query alone is treated as an active filter', () {
      const withQuery = OpportunityFilters(query: 'flutter');
      expect(withQuery.hasAnyFilter, isTrue);
    });
  });

  group('OpportunityCategory.label', () {
    test('returns friendly labels', () {
      expect(OpportunityCategory.label(OpportunityCategory.engineering), 'Engineering');
      expect(OpportunityCategory.label(OpportunityCategory.design), 'Design');
    });
    test('falls back to Other for unknown', () {
      expect(OpportunityCategory.label('unknown'), 'Other');
    });
  });
}
