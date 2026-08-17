import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _age = TextEditingController();
  final _purpose = TextEditingController();
  String? _sex;
  bool _obscure = true;
  bool _loading = false;

  static const _sexOptions = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];
  static const _purposeOptions = [
    'Study / Productivity',
    'Fitness / Workouts',
    'Cooking',
    'Work / Meetings',
    'Sports / Games',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: const BackButton(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Create your account',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Tell us a bit about you — it helps us tailor TimeFlow.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(hintText: 'Full name'),
                  validator: (v) => Validators.required(v, field: 'Name'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(hintText: 'Email'),
                  validator: Validators.email,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Password',
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                          color: AppColors.textMuted),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _age,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(hintText: 'Age'),
                  validator: Validators.age,
                ),
                const SizedBox(height: 18),
                const Text('Sex', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _sexOptions
                      .map((option) => ChoiceChip(
                            label: Text(option),
                            selected: _sex == option,
                            onSelected: (_) => setState(() => _sex = option),
                            selectedColor: AppColors.neonPurple.withValues(alpha: 0.25),
                            backgroundColor: AppColors.surfaceElevated,
                            labelStyle: TextStyle(color: _sex == option ? AppColors.neonPurple : AppColors.textSecondary),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 18),
                const Text('What will you mainly use TimeFlow for?',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _purposeOptions
                      .map((option) => ChoiceChip(
                            label: Text(option),
                            selected: _purpose.text == option,
                            onSelected: (_) => setState(() => _purpose.text = option),
                            selectedColor: AppColors.neonPink.withValues(alpha: 0.22),
                            backgroundColor: AppColors.surfaceElevated,
                            labelStyle: TextStyle(color: _purpose.text == option ? AppColors.neonPink : AppColors.textSecondary),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 24),
                if (auth.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(auth.errorMessage!, style: const TextStyle(color: AppColors.neonRed)),
                  ),
                PrimaryButton(label: 'Create account', loading: _loading, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_sex == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a sex option')));
      return;
    }
    setState(() => _loading = true);
    final success = await context.read<AuthProvider>().register(
          email: _email.text.trim(),
          password: _password.text,
          name: _name.text.trim(),
          age: int.parse(_age.text.trim()),
          sex: _sex!,
          purpose: _purpose.text.trim().isEmpty ? 'Not specified' : _purpose.text.trim(),
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (success) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _age.dispose();
    _purpose.dispose();
    super.dispose();
  }
}
