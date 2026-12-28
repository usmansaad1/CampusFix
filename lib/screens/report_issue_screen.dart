import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/complaint.dart';
import '../routes.dart';
import '../services/complaint_service.dart';
import '../services/image_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/primary_button.dart';

/// Screen 5: Report Issue. Also used to edit a Pending complaint
/// when [existing] is passed in.
class ReportIssueScreen extends StatefulWidget {
  final Complaint? existing;

  const ReportIssueScreen({super.key, this.existing});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _roomController;
  late final TextEditingController _descriptionController;
  String? _category;
  String? _block;
  String? _photo;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _titleController = TextEditingController(text: c?.title ?? '');
    _roomController = TextEditingController(text: c?.room ?? '');
    _descriptionController = TextEditingController(text: c?.description ?? '');
    _category = c?.category;
    _block = c?.block;
    _photo = c?.photoBase64;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _roomController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final photo = await ImageService.instance.pick(source);
      if (photo != null) setState(() => _photo = photo);
    } catch (e) {
      if (!mounted) return;
      Helpers.showSnack(context, 'Could not open the camera or gallery.',
          error: true);
    }
  }

  ComplaintDraft _buildDraft() {
    return ComplaintDraft(
      title: _titleController.text,
      category: _category!,
      block: _block!,
      room: _roomController.text,
      description: _descriptionController.text,
      photoBase64: _photo,
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final draft = _buildDraft();

    if (!_isEdit) {
      // New complaint: check for similar issues first.
      Navigator.pushNamed(context, Routes.similarIssues, arguments: draft);
      return;
    }

    setState(() => _saving = true);
    try {
      await ComplaintService.instance.updateDetails(widget.existing!.id, draft);
      if (!mounted) return;
      Helpers.showSnack(context, 'Complaint updated');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      Helpers.showSnack(context, 'Could not save changes. Try again.',
          error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Complaint' : 'Report Issue'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _titleController,
                  label: 'Title',
                  hint: 'e.g. WiFi not working in lab',
                  icon: Icons.title,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  validator: Validators.title,
                ),
                AppDropdown(
                  label: 'Category',
                  icon: Icons.category_outlined,
                  items: Helpers.withCurrent(Categories.all, _category),
                  initialValue: _category,
                  validator: (v) => Validators.required(v, 'Category'),
                  onChanged: (v) => setState(() => _category = v),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: AppDropdown(
                        label: 'Block',
                        icon: Icons.apartment_outlined,
                        items: Helpers.withCurrent(CampusBlocks.all, _block),
                        initialValue: _block,
                        validator: (v) => Validators.required(v, 'Block'),
                        onChanged: (v) => setState(() => _block = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        controller: _roomController,
                        label: 'Room',
                        hint: 'e.g. 204',
                        icon: Icons.door_front_door_outlined,
                        validator: Validators.room,
                      ),
                    ),
                  ],
                ),
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'What is the problem and since when?',
                  maxLines: 4,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                  keyboardType: TextInputType.multiline,
                  validator: Validators.description,
                ),
                const Text(
                  'Photo (optional)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                if (_photo != null)
                  Stack(
                    children: [
                      Base64Photo(base64Data: _photo!, height: 180),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                          ),
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => setState(() => _photo = null),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: const Text('Camera'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Gallery'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: _isEdit ? 'Save Changes' : 'Next',
                  icon: _isEdit ? Icons.save_outlined : Icons.arrow_forward,
                  isLoading: _saving,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
