import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/glass_card.dart';
import '../widgets/primary_button.dart';
import 'auth/login_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  String? _sex;
  late TextEditingController _purposeController;
  bool _editing = false;
  bool _saving = false;

  static const _sexOptions = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _ageController = TextEditingController(text: user?.age?.toString() ?? '');
    _sex = user?.sex;
    _purposeController = TextEditingController(text: user?.purpose ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const LoginScreen();
    }

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: AppColors.textPrimary),
        title: const Text('Account', style: TextStyle(color: AppColors.textPrimary)),
        actions: [
          TextButton(
            onPressed: () => setState(() => _editing = !_editing),
            child: Text(_editing ? 'Cancel' : 'Edit',
                style: const TextStyle(color: AppColors.neonPurple, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.surfaceElevated,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(user.email, style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Field(
                      label: 'Name',
                      controller: _nameController,
                      enabled: _editing,
                      validator: (v) => Validators.required(v, field: 'Name'),
                    ),
                    const SizedBox(height: 14),
                    _Field(
                      label: 'Age',
                      controller: _ageController,
                      enabled: _editing,
                      keyboardType: TextInputType.number,
                      validator: Validators.age,
                    ),
                    const SizedBox(height: 14),
                    const Text('Sex', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _sexOptions
                          .map((option) => ChoiceChip(
                                label: Text(option),
                                selected: _sex == option,
                                onSelected: _editing ? (_) => setState(() => _sex = option) : null,
                                selectedColor: AppColors.neonPurple.withAlpha((0.25*255).round()),
                                backgroundColor: AppColors.surfaceElevated,
                                labelStyle: TextStyle(
                                    color: _sex == option ? AppColors.neonPurple : AppColors.textSecondary),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    _Field(
                      label: 'Purpose of using TimeFlow',
                      controller: _purposeController,
                      enabled: _editing,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              if (_editing) ...[
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Save changes',
                  loading: _saving,
                  onPressed: () => _save(user),
                ),
              ],
              const SizedBox(height: 20),
              SecondaryButton(
                label: 'Sign out',
                icon: Icons.logout_rounded,
                color: AppColors.neonRed,
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save(AppUser user) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final updated = AppUser(
      email: user.email,
      name: _nameController.text.trim(),
      age: int.tryParse(_ageController.text.trim()),
      sex: _sex,
      purpose: _purposeController.text.trim(),
    );
    await context.read<AuthProvider>().updateProfile(updated);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _editing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _purposeController.dispose();
    super.dispose();
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const _Field({
    required this.label,
    required this.controller,
    required this.enabled,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: AppColors.textSecondary)),
    );
  }
}
