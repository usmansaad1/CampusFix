import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/complaint_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/complaint_card.dart';
import '../widgets/primary_button.dart';

/// Screen 6: Similar Issues. Before saving a new complaint, shows open
/// complaints in the same block and category so the user can tap
/// Me Too instead of posting a duplicate.
class SimilarIssuesScreen extends StatefulWidget {
  final ComplaintDraft draft;

  const SimilarIssuesScreen({super.key, required this.draft});

  @override
  State<SimilarIssuesScreen> createState() => _SimilarIssuesScreenState();
}

class _SimilarIssuesScreenState extends State<SimilarIssuesScreen> {
  late Future<List<Complaint>> _similarFuture;
  bool _submitting = false;
  String? _supportingId;

  @override
  void initState() {
    super.initState();
    _similarFuture = ComplaintService.instance.findSimilar(widget.draft);
  }

  void _goToMyComplaints() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.myComplaints,
      ModalRoute.withName(Routes.userHome),
    );
  }

  Future<void> _submitNew() async {
    setState(() => _submitting = true);
    try {
      await ComplaintService.instance.create(
        widget.draft,
        AuthService.instance.currentUser!,
      );
      if (!mounted) return;
      Helpers.showSnack(context, 'Complaint submitted successfully');
      _goToMyComplaints();
    } catch (e) {
      if (!mounted) return;
      Helpers.showSnack(context, 'Could not submit. Check your internet.',
          error: true);
      setState(() => _submitting = false);
    }
  }

  Future<void> _meToo(Complaint complaint) async {
    setState(() => _supportingId = complaint.id);
    try {
      final uid = AuthService.instance.currentUser!.id;
      final added = await ComplaintService.instance.addSupport(complaint.id, uid);
      if (!mounted) return;
      Helpers.showSnack(
        context,
        added
            ? 'Thanks! You supported "${complaint.title}".'
            : 'You have already supported this complaint.',
      );
      _goToMyComplaints();
    } catch (e) {
      if (!mounted) return;
      Helpers.showSnack(context, 'Could not add your support. Try again.',
          error: true);
      setState(() => _supportingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser!.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Similar Issues')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            label: 'Submit as New Complaint',
            icon: Icons.send_outlined,
            isLoading: _submitting,
            onPressed: _supportingId == null ? _submitNew : null,
          ),
        ),
      ),
      body: FutureBuilder<List<Complaint>>(
        future: _similarFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) return ErrorView(error: snapshot.error);
          if (!snapshot.hasData) return const LoadingView();
          final similar = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your report',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.draft.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.draft.location} • ${widget.draft.category}',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (similar.isEmpty)
                const EmptyState(
                  icon: Icons.search_off,
                  title: 'No similar issues found',
                  message:
                      'Nobody has reported this yet. Tap Submit to save your complaint.',
                )
              else ...[
                SectionTitle('${similar.length} similar issue(s) found'),
                const Text(
                  'Is your problem already here? Tap Me Too to support it '
                  'instead of posting a duplicate.',
                  style: TextStyle(color: AppColors.textMuted, height: 1.4),
                ),
                const SizedBox(height: 12),
                ...similar.map((c) {
                  final isMine = c.reportedBy == uid;
                  final supported = c.isSupportedBy(uid);
                  return ComplaintCard(
                    complaint: c,
                    onTap: () => Navigator.pushNamed(
                      context,
                      Routes.complaintDetails,
                      arguments: c.id,
                    ),
                    footer: SizedBox(
                      width: double.infinity,
                      child: isMine
                          ? const Text(
                              'You reported this complaint',
                              style: TextStyle(color: AppColors.textMuted),
                            )
                          : FilledButton.tonalIcon(
                              onPressed: supported ||
                                      _supportingId != null ||
                                      _submitting
                                  ? null
                                  : () => _meToo(c),
                              icon: _supportingId == c.id
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Icon(Icons.thumb_up_alt_outlined),
                              label: Text(
                                  supported ? 'Already supported' : 'Me Too'),
                            ),
                    ),
                  );
                }),
              ],
            ],
          );
        },
      ),
    );
  }
}
