import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/core/utils/money_utils.dart';
import 'package:vetcompagnon/providers/appointment_provider.dart';
import 'package:vetcompagnon/shared/widgets/error_state.dart';

class AppointmentSummaryScreen extends StatefulWidget {
  const AppointmentSummaryScreen({super.key, required this.appointmentId});
  final String appointmentId;

  @override
  State<AppointmentSummaryScreen> createState() => _AppointmentSummaryScreenState();
}

class _AppointmentSummaryScreenState extends State<AppointmentSummaryScreen> {
  Map<String, dynamic>? _summary;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final provider = context.read<AppointmentProvider>();
    final data = await provider.getSummary(widget.appointmentId);
    if (mounted) {
      setState(() {
        _summary = data;
        _loading = false;
        _error = data == null ? 'Impossible de charger le résumé' : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(title: const Text('Résumé de visite')), body: const Center(child: CircularProgressIndicator()));
    }
    if (_summary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Résumé de visite')),
        body: ErrorState(message: _error ?? 'Erreur', onRetry: () {
          setState(() => _loading = true);
          _loadSummary();
        }),
      );
    }

    final appointment = _summary!['appointment'] as Map<String, dynamic>? ?? {};
    final medicalActs = _summary!['medical_acts'] as List? ?? [];
    final prescriptions = _summary!['prescriptions'] as List? ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Résumé de visite')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AppointmentSection(appointment: appointment),
          const SizedBox(height: 16),
          ...medicalActs.map((act) => _MedicalActCard(act: act as Map<String, dynamic>)),
          if (prescriptions.isNotEmpty) ...[
            const SizedBox(height: 16),
            _PrescriptionsSection(prescriptions: prescriptions),
          ],
        ],
      ),
    );
  }
}

class _AppointmentSection extends StatelessWidget {
  const _AppointmentSection({required this.appointment});
  final Map<String, dynamic> appointment;

  @override
  Widget build(BuildContext context) {
    final animal = appointment['animal'] as Map<String, dynamic>? ?? {};
    final client = appointment['client'] as Map<String, dynamic>? ?? {};
    final dt = DateTime.tryParse(appointment['date']?.toString() ?? '');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rendez-vous', style: AppTextStyles.titleMedium),
            const Divider(),
            _Row(label: 'Animal', value: animal['name']?.toString() ?? '—'),
            _Row(label: 'Espèce', value: animal['species']?.toString() ?? '—'),
            _Row(label: 'Client', value: client['full_name']?.toString() ?? '—'),
            if (dt != null) _Row(label: 'Date', value: AppDateUtils.formatDateTime(dt)),
            _Row(label: 'Motif', value: appointment['motif']?.toString() ?? '—'),
            _Row(label: 'Statut', value: appointment['status']?.toString() ?? '—'),
          ],
        ),
      ),
    );
  }
}

class _MedicalActCard extends StatelessWidget {
  const _MedicalActCard({required this.act});
  final Map<String, dynamic> act;

  @override
  Widget build(BuildContext context) {
    final report = act['medical_report'] as Map<String, dynamic>?;
    final details = report?['details'] as Map<String, dynamic>?;
    final attachments = report?['attachments'] as List? ?? [];
    final performedBy = act['performed_by'] as Map<String, dynamic>? ?? {};

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(act['act_type']?.toString().replaceAll('_', ' ') ?? 'Acte'),
        subtitle: Text(
          '${act['status'] ?? ''} • ${performedBy['full_name'] ?? '—'}',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          if (report != null) ...[
            if (report['weight'] != null)
              _Row(label: 'Poids', value: '${report['weight']} kg'),
            if (report['temperature'] != null)
              _Row(label: 'Température', value: '${report['temperature']} °C'),
            if (report['notes'] != null)
              _Row(label: 'Notes', value: report['notes'].toString()),
          ],
          if (details != null) ...[
            const SizedBox(height: 8),
            Text('Détails cliniques', style: AppTextStyles.titleSmall),
            const SizedBox(height: 4),
            ...details.entries.where((e) => e.value != null && e.value.toString().isNotEmpty).map(
                  (e) => _Row(label: _humanizeKey(e.key), value: e.value.toString()),
                ),
          ],
          if (attachments.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Pièces jointes (${attachments.length})', style: AppTextStyles.titleSmall),
            const SizedBox(height: 4),
            ...attachments.map((a) {
              final att = a as Map<String, dynamic>;
              return ListTile(
                dense: true,
                leading: Icon(
                  att['file_type'] == 'PDF' ? Icons.picture_as_pdf : Icons.image,
                  size: 20,
                  color: AppColors.primary,
                ),
                title: Text(att['file_name']?.toString() ?? 'Fichier', style: AppTextStyles.bodySmall),
              );
            }),
          ],
          if (act['billing_price'] != null) ...[
            const SizedBox(height: 8),
            _Row(label: 'Tarif HT', value: MoneyUtils.formatMoney(double.tryParse(act['billing_price'].toString()) ?? 0)),
          ],
        ],
      ),
    );
  }

  String _humanizeKey(String key) {
    return key.replaceAll('_', ' ').split(' ').map((w) {
      if (w.isEmpty) return w;
      return w[0].toUpperCase() + w.substring(1);
    }).join(' ');
  }
}

class _PrescriptionsSection extends StatelessWidget {
  const _PrescriptionsSection({required this.prescriptions});
  final List prescriptions;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ordonnances', style: AppTextStyles.titleMedium),
            const Divider(),
            ...prescriptions.map((p) {
              final presc = p as Map<String, dynamic>;
              final meds = presc['medications'] as List? ?? [];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    presc['prescription_number']?.toString() ?? 'Ordonnance',
                    style: AppTextStyles.titleSmall.copyWith(color: AppColors.primary),
                  ),
                  Text(
                    'Émise par ${presc['issued_by'] ?? '—'}',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  ...meds.map((m) {
                    final med = m as Map<String, dynamic>;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.medication, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${med['medication_name'] ?? '—'} — ${med['dosage'] ?? ''} (${med['duration'] ?? ''})',
                              style: AppTextStyles.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
          ),
          Expanded(child: Text(value, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}
