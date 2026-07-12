/// Liste des propositions de RDV (VET/SUPERVISOR).
/// Permet d'accepter ou de reprogrammer les demandes des clients.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../data/models/appointment_proposal_model.dart';
import '../../../providers/appointment_proposal_provider.dart';
import '../../../shared/feedback/snackbars.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class AppointmentProposalsScreen extends StatefulWidget {
  const AppointmentProposalsScreen({super.key});

  @override
  State<AppointmentProposalsScreen> createState() => _AppointmentProposalsScreenState();
}

class _AppointmentProposalsScreenState extends State<AppointmentProposalsScreen> {
  String? _statusFilter;
  final _dateFormatter = DateFormat('dd/MM/yyyy à HH:mm');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentProposalProvider>().loadProposals(status: _statusFilter);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProposalProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Propositions de RDV'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _statusFilter = value == 'all' ? null : value);
              provider.loadProposals(status: _statusFilter);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'all', child: Text('Toutes')),
              const PopupMenuItem(value: 'PENDING', child: Text('En attente')),
              const PopupMenuItem(value: 'ACCEPTED', child: Text('Acceptées')),
              const PopupMenuItem(value: 'RESCHEDULED', child: Text('Reprogrammées')),
              const PopupMenuItem(value: 'REJECTED', child: Text('Rejetées')),
            ],
          ),
        ],
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, AppointmentProposalProvider provider) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(padding: EdgeInsets.all(16), child: ListSkeleton(itemCount: 6));
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () => provider.loadProposals(status: _statusFilter),
        );
      case ViewState.success:
        if (provider.proposals.isEmpty) {
          return EmptyState(
            icon: Icons.pending_actions,
            title: 'Aucune proposition',
            description: 'Les clients n\'ont pas encore envoyé de demandes.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadProposals(status: _statusFilter),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.proposals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _buildProposalCard(context, provider.proposals[index], provider),
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildProposalCard(
      BuildContext context,
      AppointmentProposalModel proposal,
      AppointmentProposalProvider provider,
      ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isPending = proposal.status == 'PENDING';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(Icons.pets, color: colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        proposal.animal?.name ?? 'Animal inconnu',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        proposal.client?.displayName ?? 'Client inconnu',
                        style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(proposal.status, theme),
              ],
            ),
            const SizedBox(height: 12),
            Text(proposal.motif, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text('Proposé le : ${_dateFormatter.format(proposal.proposedDate)}', style: theme.textTheme.bodySmall),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: provider.isSubmitting ? null : () => _handleReject(context, proposal, provider),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Rejeter'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: provider.isSubmitting ? null : () => _handleAccept(context, proposal, provider),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Accepter'),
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

  Widget _buildStatusChip(String status, ThemeData theme) {
    Color color;
    switch (status) {
      case 'PENDING': color = Colors.orange; break;
      case 'ACCEPTED': color = Colors.green; break;
      case 'RESCHEDULED': color = Colors.blue; break;
      case 'REJECTED': color = Colors.red; break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status, style: theme.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
    );
  }

  Future<void> _handleAccept(
      BuildContext context,
      AppointmentProposalModel proposal,
      AppointmentProposalProvider provider,
      ) async {
    final result = await provider.respondToProposal(
      proposalId: proposal.id,
      data: const ProposalResponseData(action: 'ACCEPT'),
    );

    if (!context.mounted) return;
    if (result != null) {
      AppSnackbars.success(context, 'Proposition acceptée. RDV créé automatiquement.');
    } else if (provider.actionFailure != null) {
      AppSnackbars.error(context, provider.actionFailure!.message);
    }
  }

  Future<void> _handleReject(
      BuildContext context,
      AppointmentProposalModel proposal,
      AppointmentProposalProvider provider,
      ) async {
    final result = await provider.respondToProposal(
      proposalId: proposal.id,
      data: const ProposalResponseData(action: 'REJECT'),
    );

    if (!context.mounted) return;
    if (result != null) {
      AppSnackbars.success(context, 'Proposition rejetée.');
    } else if (provider.actionFailure != null) {
      AppSnackbars.error(context, provider.actionFailure!.message);
    }
  }
}