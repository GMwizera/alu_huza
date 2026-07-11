import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:huza/theme.dart';
import 'package:huza/validators.dart';
import 'package:huza/status_views.dart';
import 'package:huza/widgets/initials_avatar.dart';
import 'package:huza/providers/auth_providers.dart';
import 'package:huza/providers/opportunity_providers.dart';
import 'package:huza/models/opportunity.dart';
import 'package:huza/providers/application_providers.dart';

class ApplyScreen extends ConsumerStatefulWidget {
  const ApplyScreen({super.key, required this.opportunityId});
  final String opportunityId;

  @override
  ConsumerState<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends ConsumerState<ApplyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _messageCtrl = TextEditingController();
  final _resumeCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _messageCtrl.dispose();
    _resumeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(Opportunity opp) async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserDocProvider).asData?.value;
    if (user == null) return;
    setState(() => _submitting = true);
    try {
      await ref.read(applicationRepositoryProvider).apply(
            opportunity: opp,
            studentUid: user.uid,
            studentName: user.displayName,
            studentEmail: user.email,
            coverMessage: _messageCtrl.text.trim(),
            resumeUrl:
                _resumeCtrl.text.trim().isEmpty ? null : _resumeCtrl.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application submitted!')),
        );
        context.pop();
      }
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(err.toString()),
            backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final oppAsync = ref.watch(opportunityByIdProvider(widget.opportunityId));

    return Scaffold(
      body: oppAsync.when(
        loading: () => const LoadingView(),
        error: (err, _) => ErrorView(message: err.toString()),
        data: (opp) {
          if (opp == null) return const Center(child: Text('Not found'));
          return SafeArea(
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
                          child: const Icon(Icons.arrow_back_rounded, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('Apply',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Row(
                              children: [
                                InitialsAvatar(
                                    name: opp.startupName, size: 46),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(opp.title,
                                          style: const TextStyle(
                                              color: AppColors.primaryDark,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15)),
                                      const SizedBox(height: 2),
                                      Text(opp.startupName,
                                          style: const TextStyle(
                                              color: AppColors.primaryDark,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text('Why are you a fit?',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(
                              'Tell the startup a bit about yourself and why this role excites you.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _messageCtrl,
                            minLines: 6,
                            maxLines: 12,
                            decoration: const InputDecoration(
                                hintText: 'Your message to the startup'),
                            validator: (v) =>
                                Validators.required(v, field: 'Message'),
                          ),
                          const SizedBox(height: 22),
                          Text('Portfolio or resume link (optional)',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _resumeCtrl,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                                hintText: 'https://your-portfolio.example.com',
                                prefixIcon: Icon(Icons.link_rounded)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: ElevatedButton(
                    onPressed: _submitting ? null : () => _submit(opp),
                    child: _submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.4))
                        : const Text('Submit application'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
