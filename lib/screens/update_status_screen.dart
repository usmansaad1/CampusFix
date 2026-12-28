import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/complaint_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_chip.dart';

/// Screen 10: Update Status (admin only). Changes the status, adds a
/// remark and notifies the reporter and supporters.
class UpdateStatusScreen extends StatefulWidget {
  final Complaint complaint;

  const UpdateStatusScreen({super.key, required this.complaint});

  @override
  State<UpdateStatusScreen> createState() => _UpdateStatusScreenState();
}

class _UpdateStatusScreenState extends State<UpdateStatusScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _remarkController;
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = widget.complaint.status;
    _remarkController = TextEditingController();
  }

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ComplaintService.instance.updateStatus(
        complaint: widget.complaint,
        newStatus: _status,
        remark: _remarkController.text,
        admin: AuthService.instance.currentUser!,
      );
      // Back to the Admin Dashboard, as in the Assignment 2 flow.
      navigator.popUntil(ModalRoute.withName(Routes.adminDashboard));
      messenger.showSnackBar(
        SnackBar(
          content: Text('Status updated to $_status. Users notified.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      Helpers.showSnack(context, 'Could not update status. Try again.',
          error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final complaint = widget.complaint;

    return Scaffold(
      appBar: AppBar(title: const Text('Update Status')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        complaint.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${complaint.location} • ${complaint.meTooCount} Me Too',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Text('Current status: '),
                          StatusChip(status: complaint.status),
                        ],
                      ),
                    ],
                  ),
                ),
                const SectionTitle('New status'),
                ...ComplaintStatus.all.map(
                  (status) => _StatusOption(
                    status: status,
                    selected: _status == status,
                    onTap: () => setState(() => _status = status),
                  ),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _remarkController,
                  label: 'Remark',
                  hint: 'e.g. Technician assigned, will be fixed by Friday',
                  icon: Icons.notes,
                  maxLines: 3,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  validator: Validators.remark,
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Save',
                  icon: Icons.check,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusOption extends StatelessWidget {
  final String status;
  final bool selected;
  final VoidCallback onTap;

  const _StatusOption({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = ComplaintStatus.color(status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? color.withValues(alpha: 0.10) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : AppColors.border,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(ComplaintStatus.icon(status), color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    status,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selected ? color : AppColors.textDark,
                    ),
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? color : AppColors.border,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
