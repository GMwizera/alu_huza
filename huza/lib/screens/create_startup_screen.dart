import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:huza/theme.dart';
import 'package:huza/validators.dart';
import 'package:huza/providers/auth_providers.dart';
import 'package:huza/models/opportunity.dart';
import 'package:huza/providers/startup_providers.dart';

class CreateStartupScreen extends ConsumerStatefulWidget {
  const CreateStartupScreen({super.key});

  @override
  ConsumerState<CreateStartupScreen> createState() => _CreateStartupScreenState();
}

class _CreateStartupScreenState extends ConsumerState<CreateStartupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _taglineCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  String _category = OpportunityCategory.engineering;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _descCtrl.dispose();
    _websiteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(startupRepositoryProvider).create(
            name: _nameCtrl.text.trim(),
            tagline: _taglineCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            category: _category,
            ownerUid: auth.uid,
            website: _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
          );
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
      appBar: AppBar(
        title: const Text('Create your startup'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text("Tell us about your venture",
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                    'Your startup will be reviewed and verified by an ALU admin before you can post opportunities.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                      hintText: 'Startup name', prefixIcon: Icon(Icons.rocket_launch_outlined)),
                  validator: (v) => Validators.required(v, field: 'Startup name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _taglineCtrl,
                  decoration: const InputDecoration(
                      hintText: 'One-line tagline', prefixIcon: Icon(Icons.short_text)),
                  validator: (v) => Validators.required(v, field: 'Tagline'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(hintText: 'What are you building?'),
                  validator: (v) => Validators.required(v, field: 'Description'),
                ),
                const SizedBox(height: 12),
                _CategoryDropdown(value: _category, onChanged: (v) => setState(() => _category = v)),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _websiteCtrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                      hintText: 'Website (optional)', prefixIcon: Icon(Icons.link)),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.4))
                      : const Text('Submit for verification'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: const InputDecoration(
          prefixIcon: Icon(Icons.category_outlined), hintText: 'Category'),
      items: OpportunityCategory.all
          .map((c) => DropdownMenuItem(value: c, child: Text(OpportunityCategory.label(c))))
          .toList(),
      onChanged: (v) => v == null ? null : onChanged(v),
    );
  }
}
