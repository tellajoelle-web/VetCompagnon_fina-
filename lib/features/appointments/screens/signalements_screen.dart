/// Liste des signalements (CLIENT ou VET/SUPERVISOR).
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/signalement_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class SignalementsScreen extends StatefulWidget {
  const SignalementsScreen({super.key});

  @override
  State<SignalementsScreen> createState() => _SignalementsScreenState();
}

class _SignalementsScreenState extends State<SignalementsScreen> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final provider = context.read<SignalementProvider>();
      if (auth.isClient) {
        provider.loadMySignalements();
      } else {
        provider.loadClinicSignalements();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<SignalementProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(auth.isClient ? 'Mes signalements' : 'Signalements reçus'),
        actions: [
          if (!auth.isClient)
            PopupMenuButton<String>(
              icon: const Icon(Icons.filter_list),
              onSelected: (value) {
                setState(() => _statusFilter = value == 'all' ? null : value);
                provider.loadClinicSignalements(status: _statusFilter);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'all', child: Text('Tous')),
                const PopupMenuItem(value: 'NEW', child: Text('Nouveaux')),
                const PopupMenuItem(
                    value: 'IN_PROGRESS', child: Text('En cours')),
                const PopupMenuItem(
                    value: 'RESOLVED', child: Text('Résolus')),
              ],
            ),
        ],
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, SignalementProvider provider) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 5),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () {
            final auth = context.read<AuthProvider>();
            if (auth.isClient) {
              provider.loadMySignalements();
            } else {
              provider.loadClinicSignalements(status: _statusFilter);
            }
          },
        );
      case ViewState.success:
        if (provider.signalements.isEmpty) {
          return EmptyState(
            icon: Icons.report_problem,
            title: 'Aucun signalement',
            description: 'Aucun signalement pour le moment.',
          );
        }
        return RefreshIndicator(
          onRefresh: () {
            final auth = context.read<AuthProvider>();
            if (auth.isClient) {
              return provider.loadMySignalements();
            } else {
              return provider.loadClinicSignalements(status: _statusFilter);
            }
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.signalements.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final signalement = provider.signalements[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: signalement.isUrgent
                        ? Colors.red.shade100
                        : Colors.orange.shade100,
                    child: Icon(
                      signalement.isUrgent ? Icons.warning : Icons.info,
                      color: signalement.isUrgent ? Colors.red : Colors.orange,
                    ),
                  ),
                  title: Text(signalement.animal?.name ?? 'Animal inconnu'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        signalement.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Statut: ${signalement.status}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  trailing: Chip(
                    label: Text(signalement.urgency),
                    backgroundColor: signalement.isUrgent
                        ? Colors.red.shade100
                        : Colors.orange.shade100,
                  ),
                ),
              );
            },
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }
}