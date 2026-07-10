import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/providers/animal_provider.dart';
import 'package:vetcompagnon/data/models/animal_model.dart';
import 'package:vetcompagnon/shared/widgets/error_state.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';

class AnimalDetailScreen extends StatefulWidget {
  const AnimalDetailScreen({super.key, required this.animalId});
  final String animalId;
  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  AnimalModel? _animal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadDetail();
    });
  }

  Future<void> _loadDetail() async {
    final animal =
        await context.read<AnimalProvider>().getAnimalDetail(widget.animalId);
    if (mounted) {
      setState(() {
        _animal = animal;
        _loading = false;
      });
    }
  }

  Future<void> _confirmArchive() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archiver'),
        content: Text(
          'Voulez-vous vraiment archiver ${_animal?.name ?? 'cet animal'} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Archiver'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<AnimalProvider>().archiveAnimal(widget.animalId);
        if (mounted) {
          AppSnackbars.success(context, 'Animal archivé');
          context.pop();
        }
      } catch (_) {
        if (mounted) {
          AppSnackbars.error(context, 'Échec de l\'archivage');
        }
      }
    }
  }

  Future<void> _showWeightDialog() async {
    final weightController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Enregistrer une pesée'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Poids (kg)',
                  hintText: 'Ex: 12.5',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: Text(AppDateUtils.formatDate(selectedDate)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setDialogState(() => selectedDate = picked);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                final weight = double.tryParse(
                  weightController.text.replaceAll(',', '.'),
                );
                if (weight == null || weight <= 0) {
                  AppSnackbars.error(ctx, 'Veuillez entrer un poids valide');
                  return;
                }
                Navigator.pop(dialogContext);
                try {
                  await context.read<AnimalProvider>().recordWeight(
                        widget.animalId,
                        weight: weight,
                        date: selectedDate.toIso8601String().split('T')[0],
                      );
                  if (mounted) {
                    AppSnackbars.success(context, 'Pesée enregistrée');
                    await _loadDetail();
                  }
                } catch (_) {
                  if (mounted) {
                    AppSnackbars.error(context, 'Échec de l\'enregistrement');
                  }
                }
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_animal?.name ?? 'Détail'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Modifier',
              onPressed: () =>
                  context.push('/animals/${widget.animalId}/edit'),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'archive') _confirmArchive();
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'archive',
                  child: ListTile(
                    leading: Icon(Icons.archive_outlined),
                    title: Text('Archiver'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _animal == null
                ? ErrorState(
                    message: 'Animal introuvable',
                    onRetry: _loadDetail,
                  )
                : Column(
                    children: [
                      const TabBar(
                        tabs: [
                          Tab(text: 'Infos'),
                          Tab(text: 'Poids'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _buildInfosTab(),
                            _buildWeightTab(),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildInfosTab() {
    final animal = _animal!;
    final hasPhoto = animal.photoUrl != null && animal.photoUrl!.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 200,
              color: AppColors.surface,
              child: hasPhoto
                  ? CachedNetworkImage(
                      imageUrl: animal.displayPhotoUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Icon(
                        Icons.pets,
                        size: 64,
                        color: AppColors.textHint,
                      ),
                    )
                  : const Icon(
                      Icons.pets,
                      size: 64,
                      color: AppColors.textHint,
                    ),
            ),
          ),
          const SizedBox(height: 16),
          _buildSectionCard('Identité', [
            _InfoRow(label: 'Nom', value: animal.name),
            _InfoRow(label: 'Espèce', value: animal.species?.name ?? '—'),
            _InfoRow(label: 'Race', value: animal.breed?.name ?? '—'),
            _InfoRow(label: 'Âge', value: animal.age ?? 'Âge inconnu'),
            _InfoRow(label: 'Sexe', value: animal.sexLabel),
            _InfoRow(
              label: 'Date de naissance',
              value: animal.birthDate != null
                  ? AppDateUtils.formatDate(
                      DateTime.tryParse(animal.birthDate!) ?? DateTime.now())
                  : '—',
            ),
            _InfoRow(label: 'Puce', value: animal.microchip ?? 'Aucun'),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard('Médical', [
            _InfoRow(label: 'Allergies', value: animal.allergies ?? 'Aucun'),
            _InfoRow(
              label: 'Maladies chroniques',
              value: animal.chronicDiseases ?? 'Aucun',
            ),
            _InfoRow(
              label: 'Notes médicales',
              value: animal.medicalNotes ?? 'Aucun',
            ),
            _InfoRow(
              label: 'Signes distinctifs',
              value: animal.colorSigns ?? 'Aucun',
            ),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard('Propriétaire', [
            _InfoRow(
              label: 'Nom',
              value: animal.owner?.fullName ?? '—',
            ),
            _InfoRow(
              label: 'Téléphone',
              value: animal.owner?.phone ?? '—',
            ),
          ]),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildWeightTab() {
    final animal = _animal!;
    final weight = animal.currentWeight;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.monitor_weight,
                    size: 40,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      weight != null
                          ? 'Poids actuel: ${weight.toString()} kg'
                          : 'Non défini',
                      style: AppTextStyles.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showWeightDialog,
            icon: const Icon(Icons.add),
            label: const Text('Enregistrer une pesée'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> rows) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.titleMedium),
            const SizedBox(height: 12),
            ...rows,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
