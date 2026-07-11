import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:huza/theme.dart';
import 'package:huza/status_views.dart';
import 'package:huza/widgets/initials_avatar.dart';
import 'package:huza/providers/opportunity_providers.dart';
import 'package:huza/providers/application_providers.dart';
import 'package:huza/models/application.dart';

class StartupApplicantsScreen extends ConsumerWidget {
  const StartupApplicantsScreen({super.key, required this.opportunityId});
  final String opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppAsync = ref.watch(opportunityByIdProvider(opportunityId));
    final appsAsync = ref.watch(applicationsForOpportunityProvider(opportunityId));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.arrow_back_rounded,
                          color: AppColors.textPrimary, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Applicants',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600)),
                        Text(oppAsync.asData?.value?.title ?? '...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: appsAsync.when(
                loading: () => const LoadingView(),
                error: (err, _) => ErrorView(message: err.toString()),
                data: (apps) {
                  if (apps.isEmpty) {
                    return const EmptyView(
                      title: 'No applicants yet',
                      subtitle:
                          'Once students apply, they will show up here for you to review.',
                      icon: Icons.person_search_rounded,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                    itemCount: apps.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (_, i) =>
                        _ApplicantCard(application: apps[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApplicantCard extends ConsumerWidget {
  const _ApplicantCard({required this.application});
  final Application application;

  Future<void> _updateStatus(
      WidgetRef ref, BuildContext ctx, ApplicationStatus next) async {
    try {
      await ref
          .read(applicationRepositoryProvider)
          .updateStatus(application.id, next);
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('Moved to ${next.label}')),
        );
      }
    } catch (err) {
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
              content: Text(err.toString()),
              backgroundColor: AppColors.danger),
        );
      }
    }
  }

  Future<void> _openResume(BuildContext ctx) async {
    final url = application.resumeUrl;
    if (url == null) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (ctx.mounted) {
      ScaffoldMessenger.of(ctx)
          .showSnackBar(SnackBar(content: Text('Cannot open $url')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialsAvatar(name: application.studentName, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(application.studentName,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(application.studentEmail,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: application.status.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(application.status.label,
                      style: TextStyle(
                          color: application.status.color,
                          fontWeight: FontWeight.w800,
                          fontSize: 10.5)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(application.coverMessage,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(height: 1.5)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (application.appliedAt != null) ...[
                  const Icon(Icons.schedule_rounded,
                      size: 12, color: AppColors.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                      'Applied ${DateFormat.yMMMd().format(application.appliedAt!)}',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppColors.textTertiary)),
                ],
                const Spacer(),
                if (application.resumeUrl != null)
                  GestureDetector(
                    onTap: () => _openResume(context),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.open_in_new_rounded,
                            size: 12, color: AppColors.primary),
                        SizedBox(width: 4),
                        Text('Portfolio',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                      ],
                    ),
                  ),
              ],
            ),
            if (_availableTransitions(application.status).isNotEmpty) ...[
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _availableTransitions(application.status))
                    GestureDetector(
                      onTap: () => _updateStatus(ref, context, s),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: s.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                          border:
                              Border.all(color: s.color.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_forward_rounded,
                                color: s.color, size: 14),
                            const SizedBox(width: 6),
                            Text(s.label,
                                style: TextStyle(
                                    color: s.color,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<ApplicationStatus> _availableTransitions(ApplicationStatus current) {
    return switch (current) {
      ApplicationStatus.applied => [
          ApplicationStatus.underReview,
          ApplicationStatus.interview,
          ApplicationStatus.rejected,
        ],
      ApplicationStatus.underReview => [
          ApplicationStatus.interview,
          ApplicationStatus.rejected,
        ],
      ApplicationStatus.interview => [
          ApplicationStatus.accepted,
          ApplicationStatus.rejected,
        ],
      ApplicationStatus.accepted => const [],
      ApplicationStatus.rejected => const [],
    };
  }
}
