/// Résumé consolidé d'un rendez-vous (BFF) — Actes médicaux + Ordonnances.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/appointment_provider.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class AppointmentSummaryScreen extends StatefulWidget {
  final String appointmentId;

  const AppointmentSummaryScreen({super.key, required this.appointmentId});

  @override
  State<AppointmentSummaryScreen> createState() =>
      _AppointmentSummaryScreenState();
}

class _AppointmentSummaryScreenState extends State<AppointmentSummaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<AppointmentProvider>()
          .loadAppointmentSummary(widget.appointmentId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Résumé médical'),
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, AppointmentProvider provider) {
    switch (provider.detailState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 5),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.detailFailure?.message,
          onRetry: () =>
              provider.loadAppointmentSummary(widget.appointmentId),
        );
      case ViewState.success:
        final summary = provider.currentSummary;
        if (summary == null) return const SizedBox.shrink();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Infos RDV
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rendez-vous',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        'Animal',
                        summary.appointment.animal?.name ?? '—',
                      ),
                      _buildInfoRow(
                        'Date',
                        _formatDateTime(summary.appointment.date),
                      ),
                      _buildInfoRow('Motif', summary.appointment.motif),
                      _buildInfoRow('Type', summary.appointment.type),
                      _buildInfoRow('Statut', summary.appointment.status),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Actes médicaux
              Text(
                'Actes médicaux (${summary.medicalActs.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (summary.medicalActs.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('Aucun acte médical')),
                  ),
                )
              else
                ...summary.medicalActs.map((act) => _buildMedicalActCard(
                  context,
                  act,
                )),
              const SizedBox(height: 16),

              // Prescriptions
              if (summary.prescriptions.isNotEmpty) ...[
                Text(
                  'Ordonnances (${summary.prescriptions.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ...summary.prescriptions.map((p) => _buildPrescriptionCard(
                  context,
                  p,
                )),
              ],
            ],
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMedicalActCard(BuildContext context, dynamic act) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          act.actType,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          'Statut: ${act.status} • Prix: ${act.billingPrice ?? '—'}€',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (act.medicalReport != null) ...[
                  if (act.medicalReport.weight != null)
                    _buildInfoRow('Poids', '${act.medicalReport.weight} kg'),
                  if (act.medicalReport.temperature != null)
                    _buildInfoRow(
                        'Température', '${act.medicalReport.temperature}°C'),
                  if (act.medicalReport.notes != null)
                    _buildInfoRow('Notes', act.medicalReport.notes!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionCard(BuildContext context, dynamic prescription) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          prescription.prescriptionNumber,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          'Délivrée: ${prescription.delivered ? 'Oui' : 'Non'}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: prescription.medications
                  .map((med) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      med.medicationName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (med.dosage != null) Text('Posologie: ${med.dosage}'),
                    if (med.frequency != null)
                      Text('Fréquence: ${med.frequency}'),
                    if (med.duration != null)
                      Text('Durée: ${med.duration}'),
                  ],
                ),
              ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}