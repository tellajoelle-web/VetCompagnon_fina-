import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/providers/staff_provider.dart';
import 'package:vetcompagnon/data/models/staff_model.dart';
import 'package:vetcompagnon/shared/widgets/empty_state.dart';
import 'package:vetcompagnon/shared/widgets/skeleton_loader.dart';
import 'package:vetcompagnon/shared/widgets/error_state.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';

import 'staff_invite_dialog.dart';

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  static const _filters = [
    ('Tous', 'ALL'),
    ('Actifs', 'ACTIVE'),
    ('Suspendus', 'SUSPENDED'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffProvider>().loadStaff();
    });
  }

  Future<void> _reload() async {
    await context.read<StaffProvider>().loadStaff();
  }

  void _showInviteDialog() {
    StaffInviteDialog.show(context);
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'SELLER':
        return 'Vendeur';
      case 'SUPERVISOR':
        return 'Superviseur';
      default:
        return role;
    }
  }

  String _initials(StaffModel s) {
    final f = s.firstName.isNotEmpty ? s.firstName[0] : '';
    final l = s.lastName.isNotEmpty ? s.lastName[0] : '';
    return (f + l).toUpperCase();
  }

  Future<void> _confirmAction(StaffModel staff, bool suspend) async {
    final provider = context.read<StaffProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(suspend ? 'Suspendre' : 'Réactiver'),
        content: Text(
          suspend
              ? 'Voulez-vous vraiment suspendre ${staff.fullName} ?'
              : 'Voulez-vous réactiver ${staff.fullName} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(suspend ? 'Suspendre' : 'Réactiver'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = suspend
        ? await provider.revokeStaff(staff.id)
        : await provider.reactivateStaff(staff.id);
    if (!mounted) return;
    if (ok) {
      AppSnackbars.success(
        context,
        suspend ? 'Membre suspendu' : 'Membre réactivé',
      );
    } else {
      AppSnackbars.error(
        context,
        suspend ? 'Échec de la suspension' : 'Échec de la réactivation',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personnel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            tooltip: 'Inviter',
            onPressed: _showInviteDialog,
          ),
        ],
      ),
      body: Consumer<StaffProvider>(
        builder: (context, provider, _) {
          final staff = provider.staff;
          final isLoading = provider.isLoading;
          final error = provider.error;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: _filters.map((f) {
                    final selected = provider.statusFilter == f.$2;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(f.$1),
                        selected: selected,
                        onSelected: (_) {
                          provider.setStatusFilter(f.$2);
                          provider.loadStaff();
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(child: _buildBody(staff, isLoading, error)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(List<StaffModel> staff, bool isLoading, String? error) {
    if (isLoading && staff.isEmpty) {
      return ListView.builder(
        itemCount: 6,
        itemBuilder: (_, __) => const SkeletonListItem(),
      );
    }
    if (staff.isEmpty && error != null) {
      return ErrorState(message: error, onRetry: _reload);
    }
    if (!isLoading && staff.isEmpty) {
      return EmptyState(
        icon: Icons.people_outline,
        title: 'Aucun membre',
        subtitle: 'Invitez des membres à votre clinique',
        actionLabel: 'Inviter',
        onAction: _showInviteDialog,
      );
    }
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: staff.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final s = staff[index];
          return _StaffCard(
            staff: s,
            initials: _initials(s),
            roleLabel: _roleLabel(s.role),
            onAction: () => _confirmAction(s, s.status == 'ACTIVE'),
          ).animate().fadeIn(delay: (index * 50).ms);
        },
      ),
    );
  }
}

class _StaffCard extends StatelessWidget {
  const _StaffCard({
    required this.staff,
    required this.initials,
    required this.roleLabel,
    required this.onAction,
  });

  final StaffModel staff;
  final String initials;
  final String roleLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final isActive = staff.status == 'ACTIVE';

    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryContainer,
          foregroundColor: AppColors.primary,
          child: Text(initials),
        ),
        title: Text(
          staff.fullName,
          style: AppTextStyles.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(staff.email, style: AppTextStyles.bodyMedium),
            const SizedBox(height: 2),
            Text(
              roleLabel,
              style: AppTextStyles.labelLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StatusChip(active: isActive),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (_) => onAction(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: isActive ? 'suspend' : 'reactivate',
                  child: Text(isActive ? 'Suspendre' : 'Réactiver'),
                ),
              ],
            ),
          ],
        ),
        onTap: onAction,
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.statusActive : AppColors.statusSuspended,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        active ? 'Actif' : 'Suspendu',
        style: AppTextStyles.labelLarge?.copyWith(color: AppColors.surface),
      ),
    );
  }
}
