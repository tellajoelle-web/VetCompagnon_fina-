/// Écran Staff — Liste du personnel + Invitation + Révocation/Réactivation.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/staff_model.dart';
import '../../../providers/staff_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';
import 'staff_invite_dialog.dart';

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffProvider>().loadStaff();
    });
  }

  Future<void> _handleInvite() async {
    final result = await showDialog<StaffInviteData>(
      context: context,
      builder: (context) => const StaffInviteDialog(),
    );

    if (result == null || !mounted) return;

    final provider = context.read<StaffProvider>();
    final staff = await provider.inviteStaff(result);

    if (!mounted) return;

    if (staff != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${staff.fullName} invité avec succès')),
      );
    } else if (provider.actionFailure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.actionFailure!.message)),
      );
    }
  }

  Future<void> _handleRevoke(StaffModel staff) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Révoquer l\'accès'),
        content: Text(
          'Êtes-vous sûr de vouloir révoquer l\'accès de ${staff.fullName} ? '
              'Il ne pourra plus se connecter à la clinique.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Révoquer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<StaffProvider>();
    final success = await provider.revokeStaff(staff.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Accès révoqué')),
      );
    } else if (provider.actionFailure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.actionFailure!.message)),
      );
    }
  }

  Future<void> _handleReactivate(StaffModel staff) async {
    final provider = context.read<StaffProvider>();
    final success = await provider.reactivateStaff(staff.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${staff.fullName} réactivé')),
      );
    } else if (provider.actionFailure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.actionFailure!.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StaffProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff clinique'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _statusFilter = value == 'all' ? null : value);
              provider.loadStaff(status: _statusFilter);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Tous')),
              const PopupMenuItem(value: 'ACTIVE', child: Text('Actifs')),
              const PopupMenuItem(value: 'SUSPENDED', child: Text('Suspendus')),
            ],
          ),
        ],
      ),
      body: _buildBody(context, provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _handleInvite,
        icon: const Icon(Icons.person_add),
        label: const Text('Inviter'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, StaffProvider provider) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 6),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () => provider.loadStaff(status: _statusFilter),
        );
      case ViewState.success:
        if (provider.staff.isEmpty) {
          return EmptyState(
            icon: Icons.groups,
            title: 'Aucun membre',
            description: 'Invitez votre premier membre du staff.',
            actionLabel: 'Inviter un membre',
            onAction: _handleInvite,
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadStaff(status: _statusFilter),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.staff.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final staff = provider.staff[index];
              return _buildStaffCard(context, staff);
            },
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStaffCard(BuildContext context, StaffModel staff) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isActive = staff.isActive;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive
              ? colorScheme.primaryContainer
              : Colors.grey.shade300,
          child: Text(
            staff.fullName.isNotEmpty ? staff.fullName[0].toUpperCase() : '?',
            style: TextStyle(
              color: isActive
                  ? colorScheme.onPrimaryContainer
                  : Colors.grey.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          staff.fullName,
          style: TextStyle(
            color: isActive ? null : Colors.grey,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(staff.email),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getRoleColor(staff.role).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _formatRole(staff.role),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _getRoleColor(staff.role),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    staff.status,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isActive ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'revoke') {
              _handleRevoke(staff);
            } else if (value == 'reactivate') {
              _handleReactivate(staff);
            }
          },
          itemBuilder: (context) => [
            if (isActive)
              const PopupMenuItem(
                value: 'revoke',
                child: Row(
                  children: [
                    Icon(Icons.block, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Révoquer'),
                  ],
                ),
              )
            else
              const PopupMenuItem(
                value: 'reactivate',
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.success),
                    SizedBox(width: 8),
                    Text('Réactiver'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'VET':
        return AppColors.primaryGreen;
      case 'SUPERVISOR':
        return Colors.purple;
      case 'SELLER':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _formatRole(String role) {
    switch (role) {
      case 'VET':
        return 'Vétérinaire';
      case 'SUPERVISOR':
        return 'Superviseur';
      case 'SELLER':
        return 'Vendeur';
      default:
        return role;
    }
  }
}