import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:huza/router.dart';
import 'package:huza/theme.dart';
import 'package:huza/status_views.dart';
import 'package:huza/widgets/hero_card.dart';
import 'package:huza/widgets/initials_avatar.dart';
import 'package:huza/providers/auth_providers.dart';
import 'package:huza/providers/opportunity_providers.dart';
import 'package:huza/models/opportunity.dart';
import 'package:huza/providers/startup_providers.dart';
import 'package:huza/models/startup.dart';

class StartupDashboardScreen extends ConsumerWidget {
  const StartupDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myStartupProvider);

    return Scaffold(
      body: async.when(
        loading: () => const LoadingView(),
        error: (err, _) => ErrorView(message: err.toString()),
        data: (startup) {
          if (startup == null) {
            return SafeArea(
              child: EmptyView(
                title: 'Create your startup',
                subtitle:
                    'You need a startup profile before you can post opportunities.',
                icon: Icons.rocket_launch_rounded,
                action: ElevatedButton(
                  onPressed: () => context.push(Routes.onboardingStartup),
                  child: const Text('Create startup'),
                ),
              ),
            );
          }
          return _Body(startup: startup);
        },
      ),
      floatingActionButton: async.asData?.value?.isVerified == true
          ? FloatingActionButton.extended(
              onPressed: () => context.push(Routes.startupPost),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New opportunity'),
            )
          : null,
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.startup});
  final Startup startup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opps = ref.watch(myStartupOpportunitiesProvider(startup.id));
    final oppList = opps.asData?.value ?? const [];
    final applicantCount =
        oppList.fold<int>(0, (sum, o) => sum + o.applicationCount);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        SafeArea(
          bottom: false,
          child: HeroGradientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _CircleIconButton(
                      icon: Icons.logout_rounded,
                      onTap: () =>
                          ref.read(authControllerProvider.notifier).signOut(),
                    ),
                    const Spacer(),
                    _VerificationBadge(status: startup.status.value),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: InitialsAvatar(name: startup.name, size: 56),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(startup.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1)),
                          const SizedBox(height: 4),
                          Text(startup.tagline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    _MetricCell(
                        label: 'Opportunities', value: oppList.length),
                    _MetricCell(label: 'Applicants', value: applicantCount),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (!startup.isVerified)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.hourglass_bottom_rounded,
                    color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Awaiting verification',
                          style: TextStyle(
                              color: AppColors.warning,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                          'An ALU admin will review your startup shortly. Posting is unlocked once you are verified.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (!startup.isVerified) const SizedBox(height: 24),
        Text('Your opportunities',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        opps.when(
          loading: () => const LoadingView(),
          error: (err, _) => ErrorView(message: err.toString()),
          data: (list) {
            if (list.isEmpty) {
              return const EmptyView(
                title: 'No opportunities yet',
                subtitle: 'Tap "New opportunity" to post your first role.',
                icon: Icons.assignment_outlined,
              );
            }
            return Column(
              children: list
                  .map((o) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _MyOpportunityTile(
                          opp: o,
                          onTap: () =>
                              context.push('/startup/applicants/${o.id}'),
                        ),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  const _VerificationBadge({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    late IconData icon;
    late String label;
    switch (status) {
      case 'verified':
        icon = Icons.verified_rounded;
        label = 'Verified';
        break;
      case 'rejected':
        icon = Icons.block_rounded;
        label = 'Rejected';
        break;
      default:
        icon = Icons.hourglass_bottom_rounded;
        label = 'Pending';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 11)),
        ],
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$value',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            Text(label,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _MyOpportunityTile extends StatelessWidget {
  const _MyOpportunityTile({required this.opp, required this.onTap});
  final Opportunity opp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (accentBg, accentFg) = AppColors.categoryAccent(opp.category);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: accentBg, borderRadius: BorderRadius.circular(16)),
              child: Icon(_icon(opp.category), color: accentFg),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(opp.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                      '${OpportunityCommitment.label(opp.commitment)} · ${OpportunityLocation.label(opp.location)}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            Column(
              children: [
                Text('${opp.applicationCount}',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                const Text('apps',
                    style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(String c) => switch (c) {
        OpportunityCategory.design => Icons.brush_rounded,
        OpportunityCategory.engineering => Icons.code_rounded,
        OpportunityCategory.marketing => Icons.campaign_rounded,
        OpportunityCategory.data => Icons.bar_chart_rounded,
        _ => Icons.grid_view_rounded,
      };
}
