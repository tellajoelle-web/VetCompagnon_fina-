/// Écran Appointments — Agenda des rendez-vous (VET) ou Mes RDV (CLIENT).
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_routes.dart';
import '../../../providers/appointment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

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
      final auth = context.read<AuthProvider>();
      final provider = context.read<AppointmentProvider>();
      if (auth.isClient) {
        provider.loadMyAppointments();
      } else {
        provider.loadAppointments();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<AppointmentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(auth.isClient ? 'Mes rendez-vous' : 'Agenda'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Filtres (date, statut, type)
            },
          ),
        ],
      ),
      body: auth.isClient
          ? _buildClientView(context, provider)
          : _buildVetView(context, provider),
      floatingActionButton: !auth.isClient
          ? FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.appointmentCreate),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau RDV'),
      )
          : null,
    );
  }

  Widget _buildClientView(BuildContext context, AppointmentProvider provider) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 5),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () => provider.loadMyAppointments(),
        );
      case ViewState.success:
        if (provider.upcomingAppointments.isEmpty &&
            provider.pastAppointments.isEmpty) {
          return EmptyState.appointments(
            actionLabel: 'Prendre un RDV',
            onAction: () => context.push(AppRoutes.appointmentCreate),
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadMyAppointments(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (provider.upcomingAppointments.isNotEmpty) ...[
                Text(
                  'À venir',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ...provider.upcomingAppointments.map(
                      (a) => _buildAppointmentCard(context, a),
                ),
                const SizedBox(height: 24),
              ],
              if (provider.pastAppointments.isNotEmpty) ...[
                Text(
                  'Passés',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                ...provider.pastAppointments.map(
                      (a) => _buildAppointmentCard(context, a, isPast: true),
                ),
              ],
            ],
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildVetView(BuildContext context, AppointmentProvider provider) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 8),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () => provider.loadAppointments(),
        );
      case ViewState.success:
        if (provider.appointments.isEmpty) {
          return EmptyState(
            icon: Icons.event_busy,
            title: 'Aucun rendez-vous',
            description: 'Aucun rendez-vous pour cette période.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadAppointments(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.appointments.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final appointment = provider.appointments[index];
              return _buildAppointmentCard(context, appointment);
            },
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAppointmentCard(
      BuildContext context,
      dynamic appointment, {
        bool isPast = false,
      }) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(appointment.status, theme);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(
          AppRoutes.appointmentDetailWithId(appointment.id),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.event,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.animal?.name ?? 'Animal inconnu',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appointment.motif,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDateTime(appointment.date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            appointment.status,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'CONFIRMED':
        return theme.colorScheme.primary;
      case 'IN_PROGRESS':
        return Colors.blue;
      case 'COMPLETED':
        return Colors.green;
      case 'CANCELED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDateTime(DateTime date) {
    final now = DateTime.now();
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
    final time = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    if (isToday) return "Aujourd'hui à $time";
    return '${date.day}/${date.month}/${date.year} à $time';
  }
}