import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/data/models/hospitalization_model.dart';
import 'package:vetcompagnon/providers/hospitalization_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';

class HospitalizationDetailScreen extends StatefulWidget {
  const HospitalizationDetailScreen({super.key, required this.hospitalizationId});
  final String hospitalizationId;

  @override
  State<HospitalizationDetailScreen> createState() => _HospitalizationDetailScreenState();
}

class _HospitalizationDetailScreenState extends State<HospitalizationDetailScreen> {
  HospitalizationModel? _hosp;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final provider = context.read<HospitalizationProvider>();
    final data = await provider.getDetail(widget.hospitalizationId);
    if (mounted) setState(() { _hosp = data; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(title: const Text('Hospitalisation')), body: const Center(child: CircularProgressIndicator()));
    }
    final h = _hosp;
    if (h == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Introuvable')));
    }

    return Scaffold(
      appBar: AppBar(title: Text(h.animal?.name ?? 'Hospitalisation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoCard(title: 'Informations', children: [
            _row('Statut', h.statusLabel),
            _row('Cage', h.cageNumber ?? '—'),
            _row('Motif d\'admission', h.admissionReason ?? '—'),
            if (h.admissionDate != null) _row('Date d\'admission', AppDateUtils.formatDateTime(DateTime.tryParse(h.admissionDate!) ?? DateTime.now())),
            if (h.dischargeDate != null) _row('Date de sortie', AppDateUtils.formatDateTime(DateTime.tryParse(h.dischargeDate!) ?? DateTime.now())),
            if (h.responsibleVet != null) _row('Vétérinaire', h.responsibleVet!.fullName),
          ]),
          const SizedBox(height: 16),
          if (h.dischargeSummary != null)
            _InfoCard(title: 'Résumé de sortie', children: [_row('Résumé', h.dischargeSummary!)]),
          if (h.dischargeInstructions != null) ...[
            const SizedBox(height: 12),
            _InfoCard(title: 'Instructions', children: [_row('Instructions', h.dischargeInstructions!)]),
          ],
          const SizedBox(height: 16),
          Text('Constantes cliniques (${h.logs.length})', style: AppTextStyles.titleMedium),
          const SizedBox(height: 8),
          ...h.logs.map((log) => _LogCard(log: log)),
          const SizedBox(height: 16),
          if (h.status == 'ADMITTED') ...[
            AppButton(text: 'Ajouter un relevé', onPressed: () => _showAddLogDialog(), icon: Icons.add),
            const SizedBox(height: 8),
            AppButton(
              text: 'Enregistrer la sortie',
              onPressed: () => _showDischargeDialog(),
              icon: Icons.exit_to_app,
            ),
          ],
          if (h.status == 'DISCHARGED' && !h.isBilled) ...[
            const SizedBox(height: 8),
            AppButton(
              text: 'Facturer le séjour',
              onPressed: () => _showBillDialog(),
              icon: Icons.receipt,
            ),
          ],
        ],
      ),
    );
  }

  String _row(String label, String value) => '$label: $value';

  void _showAddLogDialog() {
    final tempCtrl = TextEditingController();
    final weightCtrl = TextEditingController();
    final heartCtrl = TextEditingController();
    final obsCtrl = TextEditingController();
    final treatmentsCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouveau relevé de constantes'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(label: 'Température (°C)', hint: 'Temp', controller: tempCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              AppTextField(label: 'Poids (kg)', hint: 'Poids', controller: weightCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              AppTextField(label: 'FC (bpm)', hint: 'Fréquence cardiaque', controller: heartCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              AppTextField(label: 'Traitements donnés', hint: 'Traitements', controller: treatmentsCtrl),
              const SizedBox(height: 12),
              AppTextField(label: 'Observations', hint: 'Observations', controller: obsCtrl, maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = context.read<HospitalizationProvider>();
              final ok = await provider.addLog(widget.hospitalizationId, {
                'temperature': double.tryParse(tempCtrl.text),
                'weight': double.tryParse(weightCtrl.text),
                'heart_rate': int.tryParse(heartCtrl.text),
                'treatments_given': treatmentsCtrl.text.trim().isEmpty ? null : treatmentsCtrl.text.trim(),
                'observations': obsCtrl.text.trim().isEmpty ? null : obsCtrl.text.trim(),
              });
              if (mounted) AppSnackbars.success(context, ok ? 'Relevé enregistré' : 'Erreur');
              if (ok) _load();
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _showDischargeDialog() {
    final summaryCtrl = TextEditingController();
    final instrCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sortie de l\'animal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(label: 'Résumé de sortie', hint: 'Résumé', controller: summaryCtrl, maxLines: 2),
            const SizedBox(height: 12),
            AppTextField(label: 'Instructions thérapeutiques', hint: 'Instructions', controller: instrCtrl, maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () async {
              if (summaryCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              final provider = context.read<HospitalizationProvider>();
              final ok = await provider.discharge(
                widget.hospitalizationId,
                summaryCtrl.text.trim(),
                instrCtrl.text.trim().isEmpty ? 'Aucune instruction' : instrCtrl.text.trim(),
              );
              if (mounted) AppSnackbars.success(context, ok ? 'Sortie enregistrée' : 'Erreur');
              if (ok) _load();
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _showBillDialog() {
    final priceCtrl = TextEditingController(text: '30');
    final chargesCtrl = TextEditingController(text: '0');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Facturer le séjour'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(label: 'Prix par nuit (FCFA)', hint: 'Prix', controller: priceCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            AppTextField(label: 'Frais de soins (FCFA)', hint: 'Frais', controller: chargesCtrl, keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = context.read<HospitalizationProvider>();
              final ok = await provider.billStay(
                widget.hospitalizationId,
                double.tryParse(priceCtrl.text) ?? 0,
                double.tryParse(chargesCtrl.text) ?? 0,
              );
              if (mounted) AppSnackbars.success(context, ok ? 'Facture générée' : 'Erreur');
              if (ok) _load();
            },
            child: const Text('Facturer'),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});
  final String title;
  final List<String> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.titleMedium),
            const Divider(),
            ...children.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(c, style: AppTextStyles.bodyMedium),
            )),
          ],
        ),
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  const _LogCard({required this.log});
  final HospitalizationLog log;

  @override
  Widget build(BuildContext context) {
    final dt = DateTime.tryParse(log.logDatetime ?? '');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        title: Text(dt != null ? AppDateUtils.formatDateTime(dt) : 'Relevé', style: AppTextStyles.bodyMedium),
        subtitle: Text(
          [
            if (log.temperature != null) 'T: ${log.temperature}°C',
            if (log.weight != null) 'P: ${log.weight}kg',
            if (log.heartRate != null) 'FC: ${log.heartRate}',
          ].join(' • '),
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        children: [
          if (log.observations != null) ListTile(dense: true, title: Text('Observations: ${log.observations}')),
          if (log.treatmentsGiven != null) ListTile(dense: true, title: Text('Traitements: ${log.treatmentsGiven}')),
          if (log.performedBy != null) ListTile(dense: true, title: Text('Par: ${log.performedBy!.fullName}')),
        ],
      ),
    );
  }
}
