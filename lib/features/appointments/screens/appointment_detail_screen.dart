import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/data/models/appointment_model.dart';
import 'package:vetcompagnon/providers/appointment_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';

class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({super.key, required this.appointmentId});
  final String appointmentId;

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  AppointmentModel? _appointment;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAppointment();
  }

  Future<void> _loadAppointment() async {
    final provider = context.read<AppointmentProvider>();
    try {
      final appt = provider.appointments.firstWhere((a) => a.id == widget.appointmentId);
      _appointment = appt;
    } catch (_) {
      _appointment = null;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }

    final appt = _appointment;
    if (appt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rendez-vous')),
        body: const Center(child: Text('Rendez-vous introuvable')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rendez-vous'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => _handleAction(context, value, appt),
            itemBuilder: (_) => [
              if (appt.status == 'CONFIRMED' || appt.status == 'PENDING')
                const PopupMenuItem(value: 'start', child: Text('Démarrer')),
              if (appt.status == 'IN_PROGRESS' || appt.status == 'CONFIRMED')
                const PopupMenuItem(value: 'complete', child: Text('Clôturer')),
              const PopupMenuItem(value: 'cancel', child: Text('Annuler')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusBanner(appointment: appt),
          const SizedBox(height: 16),
          _InfoCard(title: 'Détails', children: [
            _InfoRow(label: 'Motif', value: appt.motif),
            _InfoRow(label: 'Type', value: appt.typeLabel),
            if (appt.dateTime != null)
              _InfoRow(label: 'Date', value: AppDateUtils.formatDateTime(appt.dateTime!)),
            if (appt.cancelReason != null)
              _InfoRow(label: 'Motif d\'annulation', value: appt.cancelReason!),
          ]),
          const SizedBox(height: 12),
          if (appt.animal != null)
            _InfoCard(title: 'Animal', children: [
              _InfoRow(label: 'Nom', value: appt.animal!.name),
              if (appt.animal!.species != null)
                _InfoRow(label: 'Espèce', value: appt.animal!.species!),
              if (appt.animal!.breed != null)
                _InfoRow(label: 'Race', value: appt.animal!.breed!),
            ]),
          const SizedBox(height: 12),
          if (appt.client != null)
            _InfoCard(title: 'Client', children: [
              _InfoRow(label: 'Nom', value: appt.client!.fullName),
              if (appt.client!.phone != null)
                _InfoRow(label: 'Téléphone', value: appt.client!.phone!),
            ]),
          const SizedBox(height: 20),
          if (appt.status == 'IN_PROGRESS' || appt.status == 'COMPLETED')
            AppButton(
              text: 'Voir le résumé médical',
              onPressed: () => context.push('/appointments/${appt.id}/summary'),
              icon: Icons.summarize,
            ),
        ],
      ),
    );
  }

  void _handleAction(BuildContext context, String action, AppointmentModel appt) async {
    final provider = context.read<AppointmentProvider>();
    switch (action) {
      case 'start':
        final ok = await provider.startAppointment(appt.id);
        if (mounted) {
          AppSnackbars.success(context, 'Rendez-vous démarré');
          if (ok) context.push('/appointments/${appt.id}/summary');
        }
        break;
      case 'complete':
        await provider.completeAppointment(appt.id);
        if (mounted) AppSnackbars.success(context, 'Rendez-vous clôturé');
        break;
      case 'cancel':
        _showCancelDialog(context, provider, appt.id);
        break;
    }
  }

  void _showCancelDialog(BuildContext context, AppointmentProvider provider, String id) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler le rendez-vous'),
        content: AppTextField(
          label: 'Motif d\'annulation',
          hint: 'Indiquez la raison...',
          controller: reasonCtrl,
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Retour')),
          TextButton(
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await provider.cancelAppointment(id, reasonCtrl.text.trim());
              if (mounted) AppSnackbars.success(context, 'Rendez-vous annulé');
            },
            child: const Text('Confirmer', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.appointment});
  final AppointmentModel appointment;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appointment.statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.event, color: appointment.statusColor, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appointment.statusLabel, style: AppTextStyles.titleLarge.copyWith(color: appointment.statusColor)),
                Text(appointment.typeLabel, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.titleMedium),
            const SizedBox(height: 8),
            ...children,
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
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
          ),
          Expanded(child: Text(value, style: AppTextStyles.bodyMedium)),
        ],
      ),
    );
  }
}
