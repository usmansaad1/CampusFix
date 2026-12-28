import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Screen 3: Sign Up. Only university emails are accepted.
/// The role (Student or Teacher) is detected from the email.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _department;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await AuthService.instance.signUp(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        department: _department!,
        phone: _phoneController.text,
      );
      if (!mounted) return;
      await _showSuccessDialog();
      if (!mounted) return;
      Navigator.pop(context); // back to Login
    } catch (e) {
      if (!mounted) return;
      Helpers.showSnack(context, AuthService.messageFor(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showSuccessDialog() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.mark_email_read_outlined,
            size: 40, color: AppColors.resolved),
        title: const Text('Account created'),
        content: Text(
          AppConfig.requireEmailVerification
              ? 'We sent a verification link to ${_emailController.text.trim()}. '
                  'Open it, then log in.'
              : 'Your account is ready. You can now log in.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Go to Login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Join CampusFix',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Use your university email to sign up.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _nameController,
                  label: 'Full name',
                  icon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.name,
                ),
                AppTextField(
                  controller: _emailController,
                  label: 'University email',
                  hint: 'bcs233034@${AppConfig.universityDomain}',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.universityEmail,
                ),
                // Shows the detected role while the user types.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _emailController,
                  builder: (context, value, _) {
                    if (Validators.universityEmail(value.text) != null) {
                      return const SizedBox.shrink();
                    }
                    final role = Helpers.detectRole(value.text);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.badge_outlined,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(
                            'You will be registered as a ${UserRole.label(role)}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                AppDropdown(
                  label: 'Department',
                  icon: Icons.apartment_outlined,
                  items: Departments.all,
                  initialValue: _department,
                  validator: (v) => Validators.required(v, 'Department'),
                  onChanged: (v) => setState(() => _department = v),
                ),
                AppTextField(
                  controller: _phoneController,
                  label: 'Phone (optional)',
                  hint: '03001234567',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'At least 8 characters with a number',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  validator: Validators.newPassword,
                ),
                AppTextField(
                  controller: _confirmController,
                  label: 'Confirm password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      Validators.confirmPassword(v, _passwordController.text),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Sign Up',
                  icon: Icons.person_add_alt_1,
                  isLoading: _loading,
                  onPressed: _signUp,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account?'),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Log In'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
