import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:huza/theme.dart';
import 'package:huza/validators.dart';
import 'package:huza/providers/auth_providers.dart';

class OnboardingStudentScreen extends ConsumerStatefulWidget {
  const OnboardingStudentScreen({super.key});

  @override
  ConsumerState<OnboardingStudentScreen> createState() => _OnboardingStudentScreenState();
}

class _OnboardingStudentScreenState extends ConsumerState<OnboardingStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationCtrl = TextEditingController(text: 'Kigali, Rwanda');
  final Set<String> _skills = {};
  final Set<String> _interests = {};
  bool _saving = false;

  final _skillOptions = const [
    'Flutter', 'Dart', 'React', 'Node.js', 'Python', 'UI Design', 'UX Research',
    'Figma', 'Marketing', 'Copywriting', 'Data Analysis', 'Excel', 'Community',
    'Product', 'Sales', 'Video Editing',
  ];

  final _interestOptions = const [
    'Engineering', 'Design', 'Marketing', 'Data', 'Operations', 'Research',
    'Content', 'Community',
  ];

  @override
  void dispose() {
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_interests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick at least one interest.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).completeStudentOnboarding(
            location: _locationCtrl.text.trim(),
            skills: _skills.toList(),
            interests: _interests.toList(),
          );
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err.toString()), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Tell us about yourself',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('We use this to recommend opportunities that fit you.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 28),
                _SectionLabel('Location'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _locationCtrl,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Kigali, Rwanda',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (v) => Validators.required(v, field: 'Location'),
                ),
                const SizedBox(height: 24),
                _SectionLabel('Interests'),
                const SizedBox(height: 8),
                _ChipMultiSelect(
                  options: _interestOptions,
                  selected: _interests,
                  onToggle: (v) => setState(() {
                    _interests.contains(v) ? _interests.remove(v) : _interests.add(v);
                  }),
                ),
                const SizedBox(height: 24),
                _SectionLabel('Skills (optional)'),
                const SizedBox(height: 8),
                _ChipMultiSelect(
                  options: _skillOptions,
                  selected: _skills,
                  onToggle: (v) => setState(() {
                    _skills.contains(v) ? _skills.remove(v) : _skills.add(v);
                  }),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.4),
                        )
                      : const Text('Finish setup'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      );
}

class _ChipMultiSelect extends StatelessWidget {
  const _ChipMultiSelect({
    required this.options,
    required this.selected,
    required this.onToggle,
  });
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final isSelected = selected.contains(o);
        return GestureDetector(
          onTap: () => onToggle(o),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              o,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
