import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:huza/theme.dart';
import 'package:huza/status_views.dart';
import 'package:huza/providers/application_providers.dart';
import 'package:huza/providers/auth_providers.dart';
import 'package:huza/providers/user_providers.dart';
import 'package:huza/providers/opportunity_providers.dart';
import 'package:huza/models/opportunity.dart';

class OpportunityDetailScreen extends ConsumerWidget {
  const OpportunityDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(opportunityByIdProvider(id));
    final myApp = ref.watch(myApplicationForOpportunityProvider(id)).asData?.value;
    final user = ref.watch(currentUserDocProvider).asData?.value;

    final bookmarked = user?.bookmarks.contains(id) ?? false;

    return Scaffold(
      body: async.when(
        loading: () => const LoadingView(),
        error: (err, _) => ErrorView(message: err.toString()),
        data: (opp) {
          if (opp == null) return const Center(child: Text('Opportunity not found'));
          final canApply = user?.isStudent ?? false;
          final alreadyApplied = myApp != null;

          return Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _Hero(
                        opp: opp,
                        bookmarked: bookmarked,
                        canBookmark: user != null && user.isStudent,
                        onBookmark: () => ref
                            .read(userRepositoryProvider)
                            .toggleBookmark(user!.uid, id, !bookmarked),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Transform.translate(
                        offset: const Offset(0, -24),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.textPrimary.withValues(alpha: 0.06),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _MetaCell(
                                    icon: Icons.access_time_rounded,
                                    label: OpportunityCommitment.label(
                                        opp.commitment),
                                  ),
                                  Container(
                                      width: 1,
                                      height: 40,
                                      color: AppColors.divider),
                                  _MetaCell(
                                    icon: Icons.place_rounded,
                                    label: OpportunityLocation.label(
                                        opp.location),
                                  ),
                                  Container(
                                      width: 1,
                                      height: 40,
                                      color: AppColors.divider),
                                  _MetaCell(
                                    icon: Icons.groups_rounded,
                                    label: '${opp.applicationCount} applied',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 140),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          Text('About the role',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          Text(opp.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      height: 1.7,
                                      color: AppColors.textSecondary)),
                          if (opp.skills.isNotEmpty) ...[
                            const SizedBox(height: 28),
                            Text('Skills you need',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: opp.skills
                                  .map((s) => _SkillChip(s))
                                  .toList(),
                            ),
                          ],
                          if (opp.hoursPerWeek != null) ...[
                            const SizedBox(height: 24),
                            _InfoBanner(
                                icon: Icons.schedule_rounded,
                                label:
                                    'Commitment: ${opp.hoursPerWeek} per week'),
                          ],
                          if (opp.postedAt != null) ...[
                            const SizedBox(height: 12),
                            _InfoBanner(
                                icon: Icons.calendar_today_rounded,
                                label: 'Posted ${_relative(opp.postedAt!)}'),
                          ],
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: canApply
                    ? ElevatedButton(
                        onPressed: alreadyApplied
                            ? null
                            : () => context.push('/apply/${opp.id}'),
                        child: Text(alreadyApplied
                            ? 'Already applied'
                            : 'Apply for this role'),
                      )
                    : OutlinedButton(
                        onPressed: null,
                        child: Text('Sign in as a student to apply'),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _relative(DateTime posted) {
    final diff = DateTime.now().difference(posted);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} hr ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return DateFormat.yMMMd().format(posted);
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.opp,
    required this.bookmarked,
    required this.canBookmark,
    required this.onBookmark,
  });

  final Opportunity opp;
  final bool bookmarked;
  final bool canBookmark;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _CurveClipper(),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 70),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.primaryGradient,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.pop(),
                  ),
                  const Spacer(),
                  if (canBookmark)
                    _CircleIconButton(
                      icon: bookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      onTap: onBookmark,
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(22),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.workspace_premium_rounded,
                    color: Colors.white, size: 34),
              ),
              const SizedBox(height: 16),
              Text(opp.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      letterSpacing: -0.4)),
              const SizedBox(height: 6),
              Text(opp.startupName,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HeroBadge(label: OpportunityCategory.label(opp.category)),
                  for (final s in opp.skills.take(2)) _HeroBadge(label: s),
                ],
              ),
            ],
          ),
        ),
      ),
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
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

class _MetaCell extends StatelessWidget {
  const _MetaCell({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 6),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12)),
        ],
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
              fontSize: 12)),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _CurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2, size.height,
      size.width, size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
