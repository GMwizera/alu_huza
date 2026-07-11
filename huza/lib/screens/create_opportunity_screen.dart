import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:huza/theme.dart';
import 'package:huza/validators.dart';
import 'package:huza/providers/startup_providers.dart';
import 'package:huza/providers/opportunity_providers.dart';
import 'package:huza/models/opportunity.dart';

class CreateOpportunityScreen extends ConsumerStatefulWidget {
  const CreateOpportunityScreen({super.key});

  @override
  ConsumerState<CreateOpportunityScreen> createState() => _CreateOpportunityScreenState();
}

class _CreateOpportunityScreenState extends ConsumerState<CreateOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _skillCtrl = TextEditingController();

  String _category = OpportunityCategory.engineering;
  String _commitment = OpportunityCommitment.partTime;
  String _location = OpportunityLocation.onCampus;
  final List<String> _skills = [];
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _hoursCtrl.dispose();
    _skillCtrl.dispose();
    super.dispose();
  }

  void _addSkill() {
    final val = _skillCtrl.text.trim();
    if (val.isEmpty || _skills.contains(val)) return;
    setState(() {
      _skills.add(val);
      _skillCtrl.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final startup = ref.read(myStartupProvider).asData?.value;
    if (startup == null || !startup.isVerified) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Your startup must be verified before posting.'),
      ));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(opportunityRepositoryProvider).create(
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            category: _category,
            skills: _skills,
            commitment: _commitment,
            location: _location,
            hoursPerWeek: _hoursCtrl.text.trim().isEmpty ? null : _hoursCtrl.text.trim(),
            startupId: startup.id,
            startupName: startup.name,
          );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Opportunity posted!')));
        context.pop();
      }
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString()), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post opportunity')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration:
                      const InputDecoration(hintText: 'Role title', prefixIcon: Icon(Icons.work_outline)),
                  validator: (v) => Validators.required(v, field: 'Title'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                      hintText: 'What will the student be working on?'),
                  validator: (v) => Validators.required(v, field: 'Description'),
                ),
                const SizedBox(height: 12),
                _Dropdown(
                  value: _category,
                  hint: 'Category',
                  icon: Icons.category_outlined,
                  options: OpportunityCategory.all,
                  labelFor: OpportunityCategory.label,
                  onChanged: (v) => setState(() => _category = v),
                ),
                const SizedBox(height: 12),
                _Dropdown(
                  value: _commitment,
                  hint: 'Commitment',
                  icon: Icons.access_time,
                  options: OpportunityCommitment.all,
                  labelFor: OpportunityCommitment.label,
                  onChanged: (v) => setState(() => _commitment = v),
                ),
                const SizedBox(height: 12),
                _Dropdown(
                  value: _location,
                  hint: 'Location',
                  icon: Icons.place_outlined,
                  options: OpportunityLocation.all,
                  labelFor: OpportunityLocation.label,
                  onChanged: (v) => setState(() => _location = v),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hoursCtrl,
                  decoration: const InputDecoration(
                      hintText: 'Hours per week (optional)',
                      prefixIcon: Icon(Icons.schedule)),
                ),
                const SizedBox(height: 20),
                Text('Skills required',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _skillCtrl,
                        onSubmitted: (_) => _addSkill(),
                        decoration:
                            const InputDecoration(hintText: 'e.g. Flutter, Figma, Copywriting'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(onPressed: _addSkill, icon: const Icon(Icons.add)),
                  ],
                ),
                if (_skills.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _skills
                        .map((s) => InputChip(
                              label: Text(s),
                              onDeleted: () => setState(() => _skills.remove(s)),
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.4))
                      : const Text('Post opportunity'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({
    required this.value,
    required this.hint,
    required this.icon,
    required this.options,
    required this.labelFor,
    required this.onChanged,
  });

  final String value;
  final String hint;
  final IconData icon;
  final List<String> options;
  final String Function(String) labelFor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(prefixIcon: Icon(icon), hintText: hint),
      items: options
          .map((o) => DropdownMenuItem(value: o, child: Text(labelFor(o))))
          .toList(),
      onChanged: (v) => v == null ? null : onChanged(v),
    );
  }
}
