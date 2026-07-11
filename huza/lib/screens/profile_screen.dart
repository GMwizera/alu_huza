import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:huza/theme.dart';
import 'package:huza/widgets/hero_card.dart';
import 'package:huza/widgets/initials_avatar.dart';
import 'package:huza/status_views.dart';
import 'package:huza/providers/application_providers.dart';
import 'package:huza/models/application.dart';
import 'package:huza/providers/auth_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserDocProvider);
    final apps = ref.watch(myApplicationsProvider).asData?.value ?? const [];

    return Scaffold(
      body: userAsync.when(
        loading: () => const LoadingView(),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (user) {
          if (user == null) return const SizedBox.shrink();
          final shortlisted =
              apps.where((a) => a.status == ApplicationStatus.interview).length;
          final accepted =
              apps.where((a) => a.status == ApplicationStatus.accepted).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
            children: [
              SafeArea(
                bottom: false,
                child: HeroGradientCard(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: InitialsAvatar(name: user.displayName, size: 84),
                      ),
                      const SizedBox(height: 14),
                      Text(user.displayName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800)),
                      if (user.location != null) ...[
                        const SizedBox(height: 4),
                        Text(user.location!,
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _StatCell(label: 'Applied', value: apps.length),
                          _StatCell(label: 'Shortlisted', value: shortlisted),
                          _StatCell(label: 'Accepted', value: accepted),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (user.skills.isNotEmpty) ...[
                _SectionTitle('Skills'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: user.skills
                      .map((s) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(s,
                                style: const TextStyle(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 24),
              ],
              _SectionTitle('Account'),
              const SizedBox(height: 10),
              _ProfileRow(
                icon: Icons.email_rounded,
                title: 'Email',
                subtitle: user.email,
              ),
              const SizedBox(height: 10),
              _ProfileRow(
                icon: Icons.bookmark_rounded,
                title: 'Saved opportunities',
                subtitle: '${user.bookmarks.length} saved',
              ),
              const SizedBox(height: 10),
              _ProfileRow(
                icon: Icons.logout_rounded,
                title: 'Sign out',
                color: AppColors.danger,
                onTap: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text('$value',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
      );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: tint, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: color ?? AppColors.textPrimary,
                          fontWeight: FontWeight.w700)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.textSecondary)),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
