import 'package:flutter/material.dart';
import 'package:huza/models/opportunity.dart';
import 'package:huza/theme.dart';
import 'package:huza/widgets/initials_avatar.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.onTap,
    this.bookmarked = false,
    this.onToggleBookmark,
  });

  final Opportunity opportunity;
  final VoidCallback onTap;
  final bool bookmarked;
  final VoidCallback? onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final (accentBg, accentFg) = AppColors.categoryAccent(opportunity.category);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: accentBg,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: Icon(_iconFor(opportunity.category), color: accentFg, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          opportunity.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800, height: 1.15),
                        ),
                      ),
                      if (onToggleBookmark != null)
                        GestureDetector(
                          onTap: onToggleBookmark,
                          child: Icon(
                            bookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                            size: 22,
                            color: bookmarked ? AppColors.primary : AppColors.textTertiary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      InitialsAvatar(name: opportunity.startupName, size: 18),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          opportunity.startupName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _MiniTag(
                        label: OpportunityCommitment.label(opportunity.commitment),
                        icon: Icons.access_time_rounded,
                      ),
                      _MiniTag(
                        label: OpportunityLocation.label(opportunity.location),
                        icon: Icons.place_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String c) => switch (c) {
        OpportunityCategory.design => Icons.brush_rounded,
        OpportunityCategory.engineering => Icons.code_rounded,
        OpportunityCategory.marketing => Icons.campaign_rounded,
        OpportunityCategory.data => Icons.bar_chart_rounded,
        _ => Icons.grid_view_rounded,
      };
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 11)),
        ],
      ),
    );
  }
}
