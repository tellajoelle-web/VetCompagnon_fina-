import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/providers/animal_provider.dart';
import 'package:vetcompagnon/data/models/animal_model.dart';
import 'package:vetcompagnon/shared/widgets/empty_state.dart';
import 'package:vetcompagnon/shared/widgets/skeleton_loader.dart';
import 'package:vetcompagnon/shared/widgets/error_state.dart';

class AnimalsListScreen extends StatefulWidget {
  const AnimalsListScreen({super.key});
  @override
  State<AnimalsListScreen> createState() => _AnimalsListScreenState();
}

class _AnimalsListScreenState extends State<AnimalsListScreen> {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  String _currentFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimalProvider>().loadAnimals(reset: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final provider = context.read<AnimalProvider>();
    setState(() {
      _showSearch = !_showSearch;
      if (!_showSearch) {
        _searchController.clear();
        provider.setSearchQuery('');
        provider.loadAnimals(reset: true);
      }
    });
  }

  void _applyFilter(String value) {
    setState(() => _currentFilter = value);
    final provider = context.read<AnimalProvider>();
    provider.setStatusFilter(value);
    provider.loadAnimals(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnimalProvider>();
    final animals = provider.animals;

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un animal...',
                  border: InputBorder.none,
                ),
                onChanged: (value) => provider.setSearchQuery(value),
                onSubmitted: (value) => provider.loadAnimals(reset: true),
              )
            : const Text('Animaux'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/animals/create'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(child: _buildBody(context, provider, animals)),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildFilterChip('Tous', 'all'),
          const SizedBox(width: 8),
          _buildFilterChip('Actifs', 'active'),
          const SizedBox(width: 8),
          _buildFilterChip('Archivés', 'inactive'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final selected = _currentFilter == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => _applyFilter(value),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AnimalProvider provider,
    List<AnimalModel> animals,
  ) {
    if (provider.isLoading && animals.isEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        itemBuilder: (context, index) => const SkeletonListItem(),
      );
    }

    if (animals.isEmpty) {
      if (provider.error != null) {
        return ErrorState(
          message: provider.error!,
          onRetry: () => provider.loadAnimals(reset: true),
        );
      }
      if (!provider.isLoading) {
        return EmptyState(
          icon: Icons.pets,
          title: 'Aucun animal',
          subtitle: 'Ajoutez votre premier animal',
          actionLabel: 'Ajouter',
          onAction: () => context.push('/animals/create'),
        );
      }
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadAnimals(reset: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: animals.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          return _buildAnimalCard(context, animals[index], index);
        },
      ),
    );
  }

  Widget _buildAnimalCard(BuildContext context, AnimalModel animal, int index) {
    final hasPhoto = animal.photoUrl != null && animal.photoUrl!.isNotEmpty;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primaryContainer,
          child: ClipOval(
            child: hasPhoto
                ? CachedNetworkImage(
                    imageUrl: animal.displayPhotoUrl!,
                    fit: BoxFit.cover,
                    width: 56,
                    height: 56,
                    placeholder: (context, url) =>
                        const Icon(Icons.pets, color: AppColors.primary),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.pets, color: AppColors.primary),
                  )
                : const Icon(Icons.pets, color: AppColors.primary),
          ),
        ),
        title: Text(
          animal.name,
          style: AppTextStyles.titleMedium,
        ),
        subtitle: Text(
          '${animal.breed?.name ?? '—'} • ${animal.age ?? 'Âge inconnu'} • ${animal.sexLabel}',
          style: AppTextStyles.bodyMedium,
        ),
        trailing: _buildStatusChip(animal.status),
        onTap: () => context.push('/animals/${animal.id}'),
      ),
    ).animate().fadeIn(delay: (index * 50).ms);
  }

  Widget _buildStatusChip(String status) {
    final isActive = status == 'ACTIVE';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? AppColors.statusActive : Colors.orange,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Actif' : 'Archivé',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
