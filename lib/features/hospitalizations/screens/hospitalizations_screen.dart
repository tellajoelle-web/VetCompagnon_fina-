/// Liste des hospitalisations (Plan des cages).
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/hospitalization_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class HospitalizationsScreen extends StatefulWidget {
  const HospitalizationsScreen({super.key});

  @override
  State<HospitalizationsScreen> createState() => _HospitalizationsScreenState();
}

class _HospitalizationsScreenState extends State<HospitalizationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HospitalizationProvider>().loadHospitalizations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HospitalizationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hospitalisations'),
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, HospitalizationProvider provider) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 5),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () => provider.loadHospitalizations(),
        );
      case ViewState.success:
        if (provider.hospitalizations.isEmpty) {
          return EmptyState(
            icon: Icons.local_hospital,
            title: 'Aucune hospitalisation',
            description: 'Aucun animal hospitalisé actuellement.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadHospitalizations(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.hospitalizations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final hosp = provider.hospitalizations[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: const Icon(Icons.pets),
                  ),
                  title: Text(hosp.animal?.name ?? 'Animal inconnu'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cage: ${hosp.cageNumber ?? '—'}'),
                      Text(
                        'Admis le: ${_formatDate(hosp.admissionDate)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  trailing: Chip(
                    label: Text(hosp.status),
                    backgroundColor: hosp.isAdmitted
                        ? Colors.green.shade100
                        : Colors.grey.shade100,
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}