import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/data/models/signalement_model.dart';
import 'package:vetcompagnon/providers/signalement_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/empty_state.dart';
import 'package:vetcompagnon/shared/widgets/error_state.dart';
import 'package:vetcompagnon/shared/widgets/skeleton_loader.dart';

class SignalementsScreen extends StatefulWidget {
  const SignalementsScreen({super.key});

  @override
  State<SignalementsScreen> createState() => _SignalementsScreenState();
}

class _SignalementsScreenState extends State<SignalementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SignalementProvider>().loadSignalements();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SignalementProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Signalements')),
      body: Column(
        children: [
          _FilterBar(provider: provider),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildBody(SignalementProvider provider) {
    if (provider.isLoading && provider.signalements.isEmpty) {
      return ListView(children: List.generate(5, (_) => const SkeletonListItem()));
    }
    if (provider.error != null && provider.signalements.isEmpty) {
      return ErrorState(message: provider.error!, onRetry: provider.loadSignalements);
    }
    if (provider.signalements.isEmpty) {
      return const EmptyState(
        icon: Icons.report_outlined,
        title: 'Aucun signalement',
        subtitle: 'Les signalements clients apparaîtront ici',
      );
    }
    return RefreshIndicator(
      onRefresh: provider.loadSignalements,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.signalements.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final s = provider.signalements[index];
          return _SignalementCard(
            signalement: s,
            onStatusChange: (newStatus) async {
              final ok = await provider.updateStatus(s.id, newStatus);
              if (mounted) {
                AppSnackbars.success(context, ok ? 'Statut mis à jour' : 'Erreur');
              }
            },
          ).animate().fadeIn(delay: Duration(milliseconds: index * 50));
        },
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.provider});
  final SignalementProvider provider;

  @override
  Widget build(BuildContext context) {
    final filters = [('', 'Tous'), ('NEW', 'Nouveaux'), ('IN_PROGRESS', 'En cours'), ('RESOLVED', 'Résolus')];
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

class _SignalementCard extends StatelessWidget {
  const _SignalementCard({required this.signalement, required this.onStatusChange});
  final SignalementModel signalement;
  final Future<void> Function(String) onStatusChange;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (signalement.urgency == 'URGENT')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.statusUrgent, borderRadius: BorderRadius.circular(8)),
                    child: const Text('URGENT', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.statusActive, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Normal', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                const Spacer(),
                Text(AppDateUtils.formatRelative(DateTime.tryParse(signalement.createdAt ?? '') ?? DateTime.now()),
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(signalement.client?.fullName ?? '—', style: AppTextStyles.bodyMedium),
                const SizedBox(width: 12),
                Icon(Icons.pets, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(signalement.animal?.name ?? '—', style: AppTextStyles.bodyMedium),
              ],
            ),
            const SizedBox(height: 6),
            Text(signalement.description, style: AppTextStyles.bodyMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            if (signalement.status == 'NEW')
              OutlinedButton.icon(
                onPressed: () => onStatusChange('IN_PROGRESS'),
                icon: const Icon(Icons.play_arrow, size: 18),
                label: const Text('Prendre en charge'),
              )
            else if (signalement.status == 'IN_PROGRESS')
              ElevatedButton.icon(
                onPressed: () => onStatusChange('RESOLVED'),
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Marquer résolu'),
              ),
          ],
        ),
      ),
    );
  }
}
