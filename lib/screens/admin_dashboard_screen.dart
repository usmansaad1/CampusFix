import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../routes.dart';
import '../services/complaint_service.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import '../widgets/complaint_card.dart';

/// Screen 9: Admin Dashboard. Live counts, filters and sorting
/// for every complaint on campus.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const String _all = 'All';
  static const String _sortSupported = 'Most supported';
  static const String _sortNewest = 'Newest';
  static const String _sortCategory = 'Category';

  String _filter = _all;
  String _sort = _sortSupported;

  List<Complaint> _applyFilterAndSort(List<Complaint> complaints) {
    final list = _filter == _all
        ? [...complaints]
        : complaints.where((c) => c.status == _filter).toList();

    switch (_sort) {
      case _sortNewest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _sortCategory:
        list.sort((a, b) {
          final byCategory = a.category.compareTo(b.category);
          return byCategory != 0
              ? byCategory
              : b.meTooCount.compareTo(a.meTooCount);
        });
      default:
        list.sort((a, b) {
          final bySupport = b.meTooCount.compareTo(a.meTooCount);
          return bySupport != 0
              ? bySupport
              : b.createdAt.compareTo(a.createdAt);
        });
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.pushNamed(context, Routes.profile),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: StreamBuilder<List<Complaint>>(
        stream: ComplaintService.instance.watchAll(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return ErrorView(error: snapshot.error);
          if (!snapshot.hasData) return const LoadingView();

          final all = snapshot.data!;
          int count(String status) =>
              all.where((c) => c.status == status).length;
          final visible = _applyFilterAndSort(all);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.6,
                children: [
                  StatCard(
                    label: 'Total complaints',
                    value: all.length,
                    color: AppColors.primary,
                    icon: Icons.assignment_outlined,
                  ),
                  StatCard(
                    label: ComplaintStatus.pending,
                    value: count(ComplaintStatus.pending),
                    color: AppColors.pending,
                    icon: ComplaintStatus.icon(ComplaintStatus.pending),
                  ),
                  StatCard(
                    label: ComplaintStatus.inProgress,
                    value: count(ComplaintStatus.inProgress),
                    color: AppColors.inProgress,
                    icon: ComplaintStatus.icon(ComplaintStatus.inProgress),
                  ),
                  StatCard(
                    label: ComplaintStatus.resolved,
                    value: count(ComplaintStatus.resolved),
                    color: AppColors.resolved,
                    icon: ComplaintStatus.icon(ComplaintStatus.resolved),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SectionTitle(
                'Complaints',
                trailing: PopupMenuButton<String>(
                  initialValue: _sort,
                  onSelected: (value) => setState(() => _sort = value),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                        value: _sortSupported, child: Text(_sortSupported)),
                    PopupMenuItem(value: _sortNewest, child: Text(_sortNewest)),
                    PopupMenuItem(
                        value: _sortCategory, child: Text(_sortCategory)),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort, size: 18, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        _sort,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [_all, ...ComplaintStatus.all].map((status) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(status),
                        selected: _filter == status,
                        onSelected: (_) => setState(() => _filter = status),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              if (visible.isEmpty)
                const EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'No complaints here',
                  message: 'Complaints matching this filter will appear here.',
                )
              else
                ...visible.map(
                  (c) => ComplaintCard(
                    complaint: c,
                    onTap: () => Navigator.pushNamed(
                      context,
                      Routes.complaintDetails,
                      arguments: c.id,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
