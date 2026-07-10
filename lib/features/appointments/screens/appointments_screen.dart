import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/data/models/appointment_model.dart';
import 'package:vetcompagnon/providers/appointment_provider.dart';
import 'package:vetcompagnon/shared/widgets/empty_state.dart';
import 'package:vetcompagnon/shared/widgets/error_state.dart';
import 'package:vetcompagnon/shared/widgets/skeleton_loader.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentProvider>().loadAppointments();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/appointments/create'),
          ),
        ],
      ),
      body: Column(
        children: [
          _FilterChips(provider: provider),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildBody(AppointmentProvider provider) {
    if (provider.isLoading && provider.appointments.isEmpty) {
      return ListView(children: List.generate(6, (_) => const SkeletonListItem()));
    }
    if (provider.error != null && provider.appointments.isEmpty) {
      return ErrorState(message: provider.error!, onRetry: () => provider.loadAppointments());
    }
    if (provider.appointments.isEmpty) {
      return const EmptyState(
        icon: Icons.calendar_today_outlined,
        title: 'Aucun rendez-vous',
        subtitle: 'Créez un nouveau rendez-vous',
      );
    }
    return RefreshIndicator(
      onRefresh: () => provider.loadAppointments(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.appointments.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final appt = provider.appointments[index];
          return _AppointmentCard(appointment: appt)
              .animate()
              .fadeIn(delay: Duration(milliseconds: index * 50));
        },
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.provider});
  final AppointmentProvider provider;

  @override
  Widget build(BuildContext context) {
    final filters = [
      ('', 'Tous'),
      ('CONFIRMED', 'Confirmés'),
      ('IN_PROGRESS', 'En cours'),
      ('COMPLETED', 'Terminés'),
      ('CANCELED', 'Annulés'),
    ];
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

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment});
  final AppointmentModel appointment;

  @override
  Widget build(BuildContext context) {
    final dt = appointment.dateTime;
    return Card(
      child: InkWell(
        onTap: () => context.push('/appointments/${appointment.id}'),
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
                      color: appointment.statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      appointment.statusLabel,
                      style: AppTextStyles.labelSmall.copyWith(color: appointment.statusColor),
                    ),
                  ),
                  const Spacer(),
                  if (dt != null)
                    Text(
                      AppDateUtils.formatDateTime(dt),
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(appointment.motif, style: AppTextStyles.titleMedium),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.pets, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    appointment.animal?.name ?? '—',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.person, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      appointment.client?.fullName ?? '—',
                      style: AppTextStyles.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.medical_services, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(appointment.typeLabel, style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
