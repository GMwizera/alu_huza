import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:huza/theme.dart';
import 'package:huza/status_views.dart';
import 'package:huza/widgets/initials_avatar.dart';
import 'package:huza/widgets/pill_segment_control.dart';
import 'package:huza/providers/application_providers.dart';
import 'package:huza/models/application.dart';

class MyApplicationsScreen extends ConsumerStatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  ConsumerState<MyApplicationsScreen> createState() =>
      _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends ConsumerState<MyApplicationsScreen> {
  int _tab = 0;

  static const _filters = [
    _TabSpec(label: 'Applied', matcher: _matchApplied),
    _TabSpec(label: 'Interview', matcher: _matchInterview),
    _TabSpec(label: 'Accepted', matcher: _matchAccepted),
    _TabSpec(label: 'All', matcher: _matchAll),
  ];

  static bool _matchApplied(Application a) =>
      a.status == ApplicationStatus.applied ||
      a.status == ApplicationStatus.underReview;
  static bool _matchInterview(Application a) =>
      a.status == ApplicationStatus.interview;
  static bool _matchAccepted(Application a) =>
      a.status == ApplicationStatus.accepted;
  static bool _matchAll(Application a) => true;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(myApplicationsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Text('My applications',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
              child: Text(
                  '${async.asData?.value.length ?? 0} total • track them across every stage',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textSecondary)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: PillSegmentControl(
                labels: _filters.map((f) => f.label).toList(),
                selectedIndex: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const LoadingView(),
                error: (err, _) => ErrorView(message: err.toString()),
                data: (all) {
                  final list = all.where(_filters[_tab].matcher).toList();
                  if (list.isEmpty) {
                    return const EmptyView(
                      title: 'Nothing here yet',
                      subtitle: 'Applications you submit will appear here.',
                      icon: Icons.inbox_outlined,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 140),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (_, i) => _AppTile(
                      application: list[i],
                      onTap: () =>
                          context.push('/opportunity/${list[i].opportunityId}'),
                    ),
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

class _TabSpec {
  const _TabSpec({required this.label, required this.matcher});
  final String label;
  final bool Function(Application) matcher;
}

class _AppTile extends StatelessWidget {
  const _AppTile({required this.application, required this.onTap});
  final Application application;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
              child: InitialsAvatar(name: application.startupName, size: 46),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(application.opportunityTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800)),
                      ),
                      _StatusPill(status: application.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(application.startupName,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded,
                          size: 12, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(
                        application.appliedAt == null
                            ? 'Applied recently'
                            : 'Applied ${_relative(application.appliedAt!)}',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ],
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _relative(DateTime when) {
    final diff = DateTime.now().difference(when);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} hr ago';
    if (diff.inDays == 1) return '1 day ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return DateFormat.yMMMd().format(when);
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(status.label,
          style: TextStyle(
              color: status.color,
              fontWeight: FontWeight.w800,
              fontSize: 10.5)),
    );
  }
}
