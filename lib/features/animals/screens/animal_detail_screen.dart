/// Détail d'un animal — Infos, pesées, dossier médical.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_routes.dart';
import '../../../providers/animal_provider.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class AnimalDetailScreen extends StatefulWidget {
  final String animalId;

  const AnimalDetailScreen({super.key, required this.animalId});

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimalProvider>().loadAnimalDetail(widget.animalId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnimalProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail animal'),
        actions: [
          if (provider.currentAnimal != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.push(
                AppRoutes.animalEditWithId(widget.animalId),
              ),
            ),
        ],
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, AnimalProvider provider) {
    switch (provider.detailState) {
      case ViewState.loading:
        return const ProfileSkeleton();
      case ViewState.error:
        return ErrorState.generic(
          message: provider.detailFailure?.message,
          onRetry: () => provider.loadAnimalDetail(widget.animalId),
        );
      case ViewState.success:
        final animal = provider.currentAnimal;
        if (animal == null) return const SizedBox.shrink();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Carte principale
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: animal.photoUrl != null
                            ? ClipOval(child: Image.network(animal.photoUrl!))
                            : const Icon(Icons.pets, size: 40),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              animal.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${animal.species?.name ?? '—'} • ${animal.breed?.name ?? ''}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              children: [
                                Chip(label: Text(animal.sex)),
                                if (animal.age != null)
                                  Chip(label: Text(animal.age!)),
                                if (animal.currentWeight != null)
                                  Chip(label: Text('${animal.currentWeight} kg')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Informations médicales
              if (animal.allergies != null ||
                  animal.chronicDiseases != null ||
                  animal.medicalNotes != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informations médicales',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        if (animal.allergies != null)
                          _buildInfoRow('Allergies', animal.allergies!),
                        if (animal.chronicDiseases != null)
                          _buildInfoRow('Maladies chroniques', animal.chronicDiseases!),
                        if (animal.medicalNotes != null)
                          _buildInfoRow('Notes', animal.medicalNotes!),
                        if (animal.microchip != null)
                          _buildInfoRow('Puce', animal.microchip!),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Actions
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.monitor_weight),
                      title: const Text('Historique des pesées'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // TODO: Afficher historique
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.medical_services),
                      title: const Text('Dossier médical'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // TODO: Afficher dossier médical
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.event),
                      title: const Text('Prendre RDV'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.appointmentCreate),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}