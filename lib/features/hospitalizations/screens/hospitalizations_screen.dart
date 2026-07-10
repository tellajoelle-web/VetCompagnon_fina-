import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/data/models/hospitalization_model.dart';
import 'package:vetcompagnon/providers/hospitalization_provider.dart';
import 'package:vetcompagnon/shared/widgets/empty_state.dart';
import 'package:vetcompagnon/shared/widgets/error_state.dart';
import 'package:vetcompagnon/shared/widgets/skeleton_loader.dart';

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
      appBar: AppBar(title: const Text('Hospitalisations')),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(HospitalizationProvider provider) {
    if (provider.isLoading && provider.hospitalizations.isEmpty) {
      return ListView(children: List.generate(5, (_) => const SkeletonListItem()));
    }
    if (provider.error != null && provider.hospitalizations.isEmpty) {
      return ErrorState(message: provider.error!, onRetry: provider.refresh);
    }
    if (provider.hospitalizations.isEmpty) {
      return const EmptyState(
        icon: Icons.local_hospital_outlined,
        title: 'Aucune hospitalisation',
        subtitle: 'Les animaux hospitalisés apparaîtront ici',
      );
    }
    return RefreshIndicator(
      onRefresh: provider.refresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.hospitalizations.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final h = provider.hospitalizations[index];
          return _HospCard(hospitalization: h)
              .animate()
              .fadeIn(delay: Duration(milliseconds: index * 50));
        },
      ),
    );
  }
}

class _HospCard extends StatelessWidget {
  const _HospCard({required this.hospitalization});
  final HospitalizationModel hospitalization;

  @override
  Widget build(BuildContext context) {
    final admitDt = DateTime.tryParse(hospitalization.admissionDate ?? '');
    return Card(
      child: InkWell(
        onTap: () => context.push('/hospitalizations/${hospitalization.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: hospitalization.statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(hospitalization.statusLabel, style: AppTextStyles.labelSmall.copyWith(color: hospitalization.statusColor)),
                  ),
                  const Spacer(),
                  if (hospitalization.cageNumber != null)
                    Row(
                      children: [
                        Icon(Icons.meeting_room, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(hospitalization.cageNumber!, style: AppTextStyles.bodySmall),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.pets, size: 20, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(hospitalization.animal?.name ?? '—', style: AppTextStyles.titleMedium),
                  if (hospitalization.animal?.speciesName != null) ...[
                    const SizedBox(width: 8),
                    Text('(${hospitalization.animal!.speciesName!})', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(hospitalization.admissionReason ?? '—', style: AppTextStyles.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              if (admitDt != null)
                Text('Admis le ${AppDateUtils.formatDateTime(admitDt)}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
