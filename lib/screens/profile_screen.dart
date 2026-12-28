import 'package:flutter/material.dart';

import '../routes.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_chip.dart';

/// Screen 12: Profile. Shows account details, lets the user edit
/// their name, department and phone, and log out.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  String? _department;
  bool _editing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService.instance.currentUser!;
    _nameController = TextEditingController(text: user.name);
    _phoneController = TextEditingController(text: user.phone);
    _department = user.department.isEmpty ? null : user.department;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _cancelEdit() {
    final user = AuthService.instance.currentUser!;
    setState(() {
      _editing = false;
      _nameController.text = user.name;
      _phoneController.text = user.phone;
      _department = user.department.isEmpty ? null : user.department;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await AuthService.instance.updateProfile(
        name: _nameController.text,
        department: _department ?? '',
        phone: _phoneController.text,
      );
      if (!mounted) return;
      setState(() => _editing = false);
      Helpers.showSnack(context, 'Profile updated');
    } catch (e) {
      if (!mounted) return;
      Helpers.showSnack(context, 'Could not save profile. Try again.',
          error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    final ok = await Helpers.confirm(
      context,
      title: 'Log out?',
      message: 'You will need to log in again to use CampusFix.',
      confirmText: 'Log Out',
    );
    if (!ok || !mounted) return;

    final navigator = Navigator.of(context);
    await AuthService.instance.logout();
    navigator.pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_editing)
            IconButton(
              tooltip: 'Edit profile',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => _editing = true),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    Helpers.initials(user.name),
                    style: const TextStyle(
                      fontSize: 30,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user.email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              Center(
                child: user.isTeacher
                    ? const FacultyTag()
                    : Chip(
                        label: Text(user.roleLabel),
                        avatar: Icon(
                          user.isAdmin
                              ? Icons.admin_panel_settings_outlined
                              : Icons.school_outlined,
                          size: 18,
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              if (_editing)
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _nameController,
                        label: 'Full name',
                        icon: Icons.person_outline,
                        textCapitalization: TextCapitalization.words,
                        validator: Validators.name,
                      ),
                      AppDropdown(
                        label: 'Department',
                        icon: Icons.apartment_outlined,
                        items: Helpers.withCurrent(
                            Departments.all, _department),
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
                        textInputAction: TextInputAction.done,
                        validator: Validators.phone,
                      ),
                      PrimaryButton(
                        label: 'Save Profile',
                        icon: Icons.save_outlined,
                        isLoading: _saving,
                        onPressed: _save,
                      ),
                      const SizedBox(height: 10),
                      PrimaryButton(
                        label: 'Cancel',
                        outlined: true,
                        onPressed: _saving ? null : _cancelEdit,
                      ),
                    ],
                  ),
                )
              else
                InfoCard(
                  child: Column(
                    children: [
                      InfoRow(
                        icon: Icons.badge_outlined,
                        label: 'Role',
                        value: user.roleLabel,
                      ),
                      InfoRow(
                        icon: Icons.apartment_outlined,
                        label: 'Department',
                        value: user.department.isEmpty ? '-' : user.department,
                      ),
                      InfoRow(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: user.phone.isEmpty ? '-' : user.phone,
                      ),
                      InfoRow(
                        icon: Icons.event_outlined,
                        label: 'Joined',
                        value: Helpers.formatDate(user.createdAt),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              if (!_editing)
                PrimaryButton(
                  label: 'Log Out',
                  icon: Icons.logout,
                  outlined: true,
                  color: AppColors.danger,
                  onPressed: _logout,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
