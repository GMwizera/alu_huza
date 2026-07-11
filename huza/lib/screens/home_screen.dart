import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:huza/router.dart';
import 'package:huza/theme.dart';
import 'package:huza/status_views.dart';
import 'package:huza/widgets/hero_card.dart';
import 'package:huza/widgets/initials_avatar.dart';
import 'package:huza/widgets/section_header.dart';
import 'package:huza/providers/auth_providers.dart';
import 'package:huza/providers/user_providers.dart';
import 'package:huza/providers/opportunity_providers.dart';
import 'package:huza/models/opportunity.dart';
import 'package:huza/widgets/opportunity_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserDocProvider).asData?.value;
    final feed = ref.watch(opportunitiesFeedProvider);

    final firstName = (user?.displayName ?? '').split(' ').first;

    return Scaffold(
      body: feed.when(
        loading: () => const LoadingView(),
        error: (err, _) => ErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(opportunitiesFeedProvider),
        ),
        data: (opportunities) {
          final recommended = _recommend(opportunities, user?.skills ?? const []);
          final recent = opportunities.take(6).toList();
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _HeroHeader(name: firstName, savedCount: user?.bookmarks.length ?? 0),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              if (recommended.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  sliver: SliverToBoxAdapter(
                    child: SectionHeader(
                      title: 'For you',
                      subtitle: 'Matched to your skills',
                      trailingLabel: 'See all',
                      onTrailingTap: () => context.go(Routes.explore),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 180,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      scrollDirection: Axis.horizontal,
                      itemCount: recommended.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (context, i) => _RecommendedCard(
                        opportunity: recommended[i],
                        onTap: () => context.push('/opportunity/${recommended[i].id}'),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Categories',
                    subtitle: 'Pick where you want to contribute',
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                sliver: SliverToBoxAdapter(child: _CategoryGrid()),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Latest openings',
                    trailingLabel: 'See all',
                    onTrailingTap: () => context.go(Routes.explore),
                  ),
                ),
              ),
              if (recent.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyView(
                    title: 'No opportunities yet',
                    subtitle: 'Check back soon — startups are joining HUZA every day.',
                    icon: Icons.explore_outlined,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 140),
                  sliver: SliverList.separated(
                    itemCount: recent.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (_, i) {
                      final o = recent[i];
                      final bookmarked = user?.bookmarks.contains(o.id) ?? false;
                      return OpportunityCard(
                        opportunity: o,
                        onTap: () => context.push('/opportunity/${o.id}'),
                        bookmarked: bookmarked,
                        onToggleBookmark: user == null
                            ? null
                            : () => ref
                                .read(userRepositoryProvider)
                                .toggleBookmark(user.uid, o.id, !bookmarked),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  List<Opportunity> _recommend(List<Opportunity> all, List<String> mySkills) {
    if (mySkills.isEmpty) return all.take(4).toList();
    final lower = mySkills.map((s) => s.toLowerCase()).toSet();
    final scored = all.map((o) {
      final matches = o.skills.where((s) => lower.contains(s.toLowerCase())).length;
      return MapEntry(o, matches);
    }).where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (scored.isEmpty) return all.take(4).toList();
    return scored.take(4).map((e) => e.key).toList();
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.name, required this.savedCount});
  final String name;
  final int savedCount;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _WaveClipper(),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 60),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? 'Hello 👋' : 'Hi, $name 👋',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Find where\nyou belong.',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 30,
                              height: 1.1,
                              letterSpacing: -0.6),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: InitialsAvatar(name: name.isEmpty ? '?' : name, size: 46),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _HeroPill(icon: Icons.bookmark_rounded, label: '$savedCount saved'),
                  const SizedBox(width: 8),
                  const _HeroPill(icon: Icons.trending_up_rounded, label: 'Live feed'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width * 0.25, size.height,
      size.width * 0.5, size.height - 20,
    );
    path.quadraticBezierTo(
      size.width * 0.78, size.height - 45,
      size.width, size.height - 15,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _CategoryGrid extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = OpportunityCategory.all;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 0.95,
      children: cats.map((c) => _CategoryTile(category: c, ref: ref)).toList(),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.ref});
  final String category;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppColors.categoryAccent(category);
    return GestureDetector(
      onTap: () {
        ref.read(feedFilterProvider.notifier).update(
              ref.read(feedFilterProvider).copyWith(category: category),
            );
        context.go(Routes.explore);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon(category), color: fg, size: 20),
            ),
            Text(OpportunityCategory.label(category),
                style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w800,
                    fontSize: 14)),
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

class _RecommendedCard extends StatelessWidget {
  const _RecommendedCard({required this.opportunity, required this.onTap});
  final Opportunity opportunity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 260,
        child: HeroGradientCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text('Match',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(opportunity.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.2)),
              const SizedBox(height: 6),
              Text(opportunity.startupName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              Wrap(
                spacing: 6,
                children: opportunity.skills.take(2).map((s) => _SkillPill(s)).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillPill extends StatelessWidget {
  const _SkillPill(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
