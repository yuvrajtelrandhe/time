import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/primary_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _token = TextEditingController();
  final _newPassword = TextEditingController();
  bool _codeSent = false;
  bool _loading = false;
  String? _sentToken; // shown in place of an actual email inbox

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: const BackButton(color: AppColors.textPrimary),
        title: const Text('Reset password', style: TextStyle(color: AppColors.textPrimary)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _codeSent
                      ? 'Enter the code we generated and choose a new password.'
                      : 'Enter your account email and we\'ll send a reset code.',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _email,
                  enabled: !_codeSent,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(hintText: 'Email'),
                  validator: Validators.email,
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 14),
                  if (_sentToken != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Demo mode — your reset code is $_sentToken',
                        style: const TextStyle(color: AppColors.neonGreen, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  TextFormField(
                    controller: _token,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(hintText: '6-digit code'),
                    validator: (v) => Validators.required(v, field: 'Code'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _newPassword,
                    obscureText: true,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(hintText: 'New password'),
                    validator: Validators.password,
                  ),
                ],
                const SizedBox(height: 22),
                if (auth.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(auth.errorMessage!, style: const TextStyle(color: AppColors.neonRed)),
                  ),
                PrimaryButton(
                  label: _codeSent ? 'Set new password' : 'Send reset code',
                  loading: _loading,
                  onPressed: _codeSent ? _resetPassword : _sendCode,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendCode() async {
    if (Validators.email(_email.text) != null) {
      setState(() {}); // trigger form validation display
      _formKey.currentState?.validate();
      return;
    }
    setState(() => _loading = true);
    final token = await context.read<AuthProvider>().requestPasswordReset(_email.text.trim());
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (token != null) {
        _codeSent = true;
        _sentToken = token;
      }
    });
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final success = await context.read<AuthProvider>().resetPassword(
          _email.text.trim(),
          _token.text.trim(),
          _newPassword.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Password updated — please sign in')));
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _token.dispose();
    _newPassword.dispose();
    super.dispose();
  }
}
