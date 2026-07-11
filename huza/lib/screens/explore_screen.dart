import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:huza/theme.dart';
import 'package:huza/status_views.dart';
import 'package:huza/providers/auth_providers.dart';
import 'package:huza/providers/user_providers.dart';
import 'package:huza/providers/opportunity_providers.dart';
import 'package:huza/models/opportunity.dart';
import 'package:huza/widgets/opportunity_card.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final currentQuery = ref.read(feedFilterProvider).query;
    if (currentQuery != null) _searchCtrl.text = currentQuery;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _setFilters(OpportunityFilters filters) {
    ref.read(feedFilterProvider.notifier).update(filters);
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(feedFilterProvider);
    final feed = ref.watch(filteredOpportunitiesProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
              child: Row(
                children: [
                  Text('Explore',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  if (filters.hasAnyFilter)
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        _setFilters(const OpportunityFilters());
                      },
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text('Clear all',
                            style: TextStyle(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => _setFilters(
                    filters.copyWith(query: v, clearQuery: v.isEmpty)),
                decoration: InputDecoration(
                  hintText: 'Search opportunities…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  fillColor: AppColors.surface,
                ),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _Filter(
                    label: 'Category',
                    value: filters.category == null
                        ? null
                        : OpportunityCategory.label(filters.category!),
                    onTap: () => _pickCategory(filters),
                    onClear: () =>
                        _setFilters(filters.copyWith(clearCategory: true)),
                  ),
                  const SizedBox(width: 8),
                  _Filter(
                    label: 'Commitment',
                    value: filters.commitment == null
                        ? null
                        : OpportunityCommitment.label(filters.commitment!),
                    onTap: () => _pickCommitment(filters),
                    onClear: () =>
                        _setFilters(filters.copyWith(clearCommitment: true)),
                  ),
                  const SizedBox(width: 8),
                  _Filter(
                    label: 'Location',
                    value: filters.location == null
                        ? null
                        : OpportunityLocation.label(filters.location!),
                    onTap: () => _pickLocation(filters),
                    onClear: () =>
                        _setFilters(filters.copyWith(clearLocation: true)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: feed.when(
                loading: () => const LoadingView(),
                error: (err, _) => ErrorView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(filteredOpportunitiesProvider),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return const EmptyView(
                      title: 'No matches',
                      subtitle:
                          'Try adjusting your filters or searching for something else.',
                      icon: Icons.search_off_rounded,
                    );
                  }
                  final user =
                      ref.watch(currentUserDocProvider).asData?.value;
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 140),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (_, i) {
                      final o = list[i];
                      final bookmarked =
                          user?.bookmarks.contains(o.id) ?? false;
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCategory(OpportunityFilters current) async {
    final choice = await _showPicker(
      title: 'Category',
      options: OpportunityCategory.all,
      labelFor: OpportunityCategory.label,
      selected: current.category,
    );
    if (choice == null) return;
    _setFilters(current.copyWith(category: choice));
  }

  Future<void> _pickCommitment(OpportunityFilters current) async {
    final choice = await _showPicker(
      title: 'Commitment',
      options: OpportunityCommitment.all,
      labelFor: OpportunityCommitment.label,
      selected: current.commitment,
    );
    if (choice == null) return;
    _setFilters(current.copyWith(commitment: choice));
  }

  Future<void> _pickLocation(OpportunityFilters current) async {
    final choice = await _showPicker(
      title: 'Location',
      options: OpportunityLocation.all,
      labelFor: OpportunityLocation.label,
      selected: current.location,
    );
    if (choice == null) return;
    _setFilters(current.copyWith(location: choice));
  }

  Future<String?> _showPicker({
    required String title,
    required List<String> options,
    required String Function(String) labelFor,
    required String? selected,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Text(title,
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              ...options.map((o) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(labelFor(o)),
                    trailing: o == selected
                        ? const Icon(Icons.check_circle,
                            color: AppColors.primary)
                        : null,
                    onTap: () => Navigator.pop(ctx, o),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
  });
  final String label;
  final String? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final active = value != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: active ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          children: [
            Text(
              value ?? label,
              style: TextStyle(
                color: active ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
            if (active)
              GestureDetector(
                onTap: onClear,
                child:
                    const Icon(Icons.close_rounded, size: 16, color: Colors.white),
              )
            else
              const Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
