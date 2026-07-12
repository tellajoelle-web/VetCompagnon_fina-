/// Liste des animaux avec recherche, filtres et pagination.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_routes.dart';
import '../../../providers/animal_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class AnimalsListScreen extends StatefulWidget {
  const AnimalsListScreen({super.key});

  @override
  State<AnimalsListScreen> createState() => _AnimalsListScreenState();
}

class _AnimalsListScreenState extends State<AnimalsListScreen> {
  final _searchController = TextEditingController();
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimalProvider>().loadAnimals();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    context.read<AnimalProvider>().loadAnimals(search: query, status: _statusFilter);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnimalProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes animaux'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _statusFilter = value == 'all' ? null : value);
              provider.loadAnimals(status: _statusFilter, search: _searchController.text);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Tous')),
              const PopupMenuItem(value: 'ACTIVE', child: Text('Actifs')),
              const PopupMenuItem(value: 'ARCHIVED', child: Text('Archivés')),
              const PopupMenuItem(value: 'DECEASED', child: Text('Décédés')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un animal...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearch('');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _onSearch,
            ),
          ),

          // Contenu
          Expanded(
            child: _buildBody(context, provider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.animalCreate),
        icon: const Icon(Icons.add),
        label: const Text('Nouvel animal'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AnimalProvider provider) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 6),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () => provider.loadAnimals(),
        );
      case ViewState.success:
        if (provider.animals.isEmpty) {
          return EmptyState.animals(
            onAction: () => context.push(AppRoutes.animalCreate),
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadAnimals(refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.animals.length,
            itemBuilder: (context, index) {
              final animal = provider.animals[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: animal.photoUrl != null
                        ? ClipOval(child: Image.network(animal.photoUrl!))
                        : const Icon(Icons.pets),
                  ),
                  title: Text(animal.name),
                  subtitle: Text(
                    '${animal.species?.name ?? '—'} • ${animal.breed?.name ?? ''}',
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (animal.currentWeight != null)
                        Text(
                          '${animal.currentWeight} kg',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      Chip(
                        label: Text(animal.sex),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                  onTap: () => context.push(
                    AppRoutes.animalDetailWithId(animal.id),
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