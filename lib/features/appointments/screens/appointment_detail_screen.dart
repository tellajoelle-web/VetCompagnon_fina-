/// Détail d'un rendez-vous.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_routes.dart';
import '../../../providers/appointment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final String appointmentId;

  const AppointmentDetailScreen({super.key, required this.appointmentId});

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<AppointmentProvider>()
          .loadAppointmentDetail(widget.appointmentId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du RDV'),
        actions: [
          if (provider.currentAppointment != null &&
              (auth.isVet || auth.isSupervisor))
            PopupMenuButton<String>(
              onSelected: (action) => _handleAction(context, action),
              itemBuilder: (context) => [
                if (provider.currentAppointment!.status == 'CONFIRMED')
                  const PopupMenuItem(
                    value: 'start',
                    child: Text('Démarrer'),
                  ),
                if (provider.currentAppointment!.status == 'IN_PROGRESS')
                  const PopupMenuItem(
                    value: 'complete',
                    child: Text('Clôturer'),
                  ),
                if (provider.currentAppointment!.status != 'CANCELED' &&
                    provider.currentAppointment!.status != 'COMPLETED')
                  const PopupMenuItem(
                    value: 'cancel',
                    child: Text('Annuler'),
                  ),
              ],
            ),
        ],
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, AppointmentProvider provider) {
    switch (provider.detailState) {
      case ViewState.loading:
        return const ProfileSkeleton();
      case ViewState.error:
        return ErrorState.generic(
          message: provider.detailFailure?.message,
          onRetry: () =>
              provider.loadAppointmentDetail(widget.appointmentId),
        );
      case ViewState.success:
        final appointment = provider.currentAppointment;
        if (appointment == null) return const SizedBox.shrink();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Carte principale
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.event, size: 32),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appointment.animal?.name ?? 'Animal',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  appointment.type,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(appointment.status),
                            backgroundColor:
                            _getStatusColor(appointment.status)
                                .withOpacity(0.1),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _buildInfoRow(
                        'Date',
                        _formatDateTime(appointment.date),
                        Icons.calendar_today,
                      ),
                      _buildInfoRow(
                        'Motif',
                        appointment.motif,
                        Icons.notes,
                      ),
                      if (appointment.client != null)
                        _buildInfoRow(
                          'Client',
                          appointment.client!.displayName,
                          Icons.person,
                        ),
                      if (appointment.cancelReason != null)
                        _buildInfoRow(
                          'Raison annulation',
                          appointment.cancelReason!,
                          Icons.cancel,
                        ),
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
                      leading: const Icon(Icons.summarize),
                      title: const Text('Résumé médical'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(
                        AppRoutes.appointmentSummaryWithId(widget.appointmentId),
                      ),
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

  Future<void> _handleAction(BuildContext context, String action) async {
    final provider = context.read<AppointmentProvider>();

    switch (action) {
      case 'start':
        final result = await provider.startAppointment(widget.appointmentId);
        if (!mounted) return;
        if (result != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('RDV démarré')),
          );
        }
        break;
      case 'complete':
        final success =
        await provider.completeAppointment(widget.appointmentId);
        if (!mounted) return;
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('RDV clôturé')),
          );
        }
        break;
      case 'cancel':
        final reason = await showDialog<String>(
          context: context,
          builder: (context) {
            final controller = TextEditingController();
            return AlertDialog(
              title: const Text('Annuler le RDV'),
              content: TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Motif d\'annulation',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Retour'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, controller.text),
                  child: const Text('Annuler le RDV'),
                ),
              ],
            );
          },
        );
        if (reason == null || reason.isEmpty || !mounted) return;
        final success = await provider.cancelAppointment(
          id: widget.appointmentId,
          cancelReason: reason,
        );
        if (!mounted) return;
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('RDV annulé')),
          );
        }
        break;
    }
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'CONFIRMED':
        return Colors.blue;
      case 'IN_PROGRESS':
        return Colors.purple;
      case 'COMPLETED':
        return Colors.green;
      case 'CANCELED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}