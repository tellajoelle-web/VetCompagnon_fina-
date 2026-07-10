import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/data/models/appointment_proposal_model.dart';
import 'package:vetcompagnon/providers/appointment_proposal_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/empty_state.dart';
import 'package:vetcompagnon/shared/widgets/error_state.dart';
import 'package:vetcompagnon/shared/widgets/skeleton_loader.dart';

class AppointmentProposalsScreen extends StatefulWidget {
  const AppointmentProposalsScreen({super.key});

  @override
  State<AppointmentProposalsScreen> createState() => _AppointmentProposalsScreenState();
}

class _AppointmentProposalsScreenState extends State<AppointmentProposalsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentProposalProvider>().loadProposals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProposalProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Propositions de RDV')),
      body: Column(
        children: [
          _FilterBar(provider: provider),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildBody(AppointmentProposalProvider provider) {
    if (provider.isLoading && provider.proposals.isEmpty) {
      return ListView(children: List.generate(4, (_) => const SkeletonListItem()));
    }
    if (provider.error != null && provider.proposals.isEmpty) {
      return ErrorState(message: provider.error!, onRetry: provider.loadProposals);
    }
    if (provider.proposals.isEmpty) {
      return const EmptyState(
        icon: Icons.schedule_outlined,
        title: 'Aucune proposition',
        subtitle: 'Les demandes de RDV des clients apparaîtront ici',
      );
    }
    return RefreshIndicator(
      onRefresh: provider.loadProposals,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.proposals.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final p = provider.proposals[index];
          return _ProposalCard(
            proposal: p,
            onAccept: () => _respond(provider, p.id, 'ACCEPT'),
            onReschedule: () => _showRescheduleDialog(provider, p.id),
          ).animate().fadeIn(delay: Duration(milliseconds: index * 50));
        },
      ),
    );
  }

  Future<void> _respond(AppointmentProposalProvider provider, String id, String action, {String? newDate}) async {
    final ok = await provider.respondToProposal(id, action, newDate: newDate);
    if (mounted) {
      AppSnackbars.success(context, ok ? 'Proposition traitée' : 'Erreur');
    }
  }

  void _showRescheduleDialog(AppointmentProposalProvider provider, String id) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time == null || !mounted) return;
    final dt = DateTime(picked.year, picked.month, picked.day, time.hour, time.minute);
    _respond(provider, id, 'RESCHEDULE', newDate: dt.toUtc().toIso8601String());
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.provider});
  final AppointmentProposalProvider provider;

  @override
  Widget build(BuildContext context) {
    final filters = [('', 'Tous'), ('PENDING', 'En attente'), ('ACCEPTED', 'Acceptées'), ('RESCHEDULED', 'Reprogrammées'), ('REJECTED', 'Refusées')];
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: filters.map((f) {
          final selected = provider.statusFilter == f.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(f.$2),
              selected: selected,
              onSelected: (_) => provider.setStatusFilter(f.$1),
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textSecondary),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.proposal, required this.onAccept, required this.onReschedule});
  final AppointmentProposal proposal;
  final VoidCallback onAccept;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    final dt = proposal.dateTime;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(proposal.client?.fullName ?? '—', style: AppTextStyles.bodyMedium),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: proposal.statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(proposal.statusLabel, style: AppTextStyles.labelSmall.copyWith(color: proposal.statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.pets, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(proposal.animal?.name ?? '—', style: AppTextStyles.bodyMedium),
                const SizedBox(width: 12),
                Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                if (dt != null) Text(AppDateUtils.formatDateTime(dt), style: AppTextStyles.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(proposal.motif, style: AppTextStyles.bodyMedium),
            if (proposal.status == 'PENDING') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onAccept,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Accepter'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusActive),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReschedule,
                      icon: const Icon(Icons.edit_calendar, size: 18),
                      label: const Text('Reprogrammer'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
