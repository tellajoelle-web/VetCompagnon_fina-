/// Détail d'une hospitalisation avec logs cliniques.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../providers/hospitalization_provider.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class HospitalizationDetailScreen extends StatefulWidget {
  final String hospitalizationId;
  const HospitalizationDetailScreen({super.key, required this.hospitalizationId});

  @override
  State<HospitalizationDetailScreen> createState() => _HospitalizationDetailScreenState();
}

class _HospitalizationDetailScreenState extends State<HospitalizationDetailScreen> {
  final _dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HospitalizationProvider>().loadHospitalizationDetail(widget.hospitalizationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HospitalizationProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Détail hospitalisation')),
      body: _buildBody(context, provider, theme),
    );
  }

  Widget _buildBody(BuildContext context, HospitalizationProvider provider, ThemeData theme) {
    switch (provider.detailState) {
      case ViewState.loading:
        return const Padding(padding: EdgeInsets.all(16), child: ListSkeleton(itemCount: 4));
      case ViewState.error:
        return ErrorState.generic(
          message: provider.detailFailure?.message,
          onRetry: () => provider.loadHospitalizationDetail(widget.hospitalizationId),
        );
      case ViewState.success:
        final hosp = provider.currentHospitalization;
        if (hosp == null) return const SizedBox.shrink();
        return _buildContent(context, hosp, theme);
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildContent(BuildContext context, dynamic hosp, ThemeData theme) {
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
                        width: 64, height: 64,
                        decoration: BoxDecoration(color: theme.colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.pets, size: 32, color: theme.colorScheme.onPrimaryContainer),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(hosp.animal?.name ?? 'Animal inconnu', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                            Text('Cage: ${hosp.cageNumber ?? '—'}', style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      _buildStatusChip(hosp.status, theme),
                    ],
                  ),
                  const Divider(height: 24),
                  _infoRow('Admis le', _dateFormatter.format(hosp.admissionDate)),
                  if (hosp.admissionReason != null) _infoRow('Motif', hosp.admissionReason!),
                  if (hosp.responsibleVet != null) _infoRow('Vétérinaire', hosp.responsibleVet!.displayName),
                  if (hosp.isBilled) _infoRow('Facturation', '✅ Facturé', color: Colors.green),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Logs cliniques
          Text('Logs cliniques (${hosp.logs.length})', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          if (hosp.logs.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Aucun log enregistré'))))
          else
            _buildLogsTimeline(context, hosp.logs, theme),
        ],
      ),
    );
  }

  Widget _buildLogsTimeline(BuildContext context, List<dynamic> logs, ThemeData theme) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[logs.length - 1 - index]; // Ordre chronologique descendant
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest, shape: BoxShape.circle),
                child: Icon(Icons.monitor_heart, size: 20, color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.performedBy?.displayName ?? 'Personnel inconnu',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _dateFormatter.format(log.logDatetime),
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        _vitalsGrid(log, theme),
                        if (log.observations != null || log.treatmentsGiven != null) ...[
                          const Divider(height: 12),
                          if (log.treatmentsGiven != null) Text('💊 ${log.treatmentsGiven}', style: theme.textTheme.bodySmall),
                          if (log.observations != null) Text('📝 ${log.observations}', style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _vitalsGrid(dynamic log, ThemeData theme) {
    final items = <Widget>[];
    if (log.weight != null) items.add(_vitalItem('Poids', '${log.weight} kg', theme));
    if (log.temperature != null) items.add(_vitalItem('Temp.', '${log.temperature}°C', theme));
    if (log.heartRate != null) items.add(_vitalItem('FC', '${log.heartRate} bpm', theme));
    if (log.respiratoryRate != null) items.add(_vitalItem('FR', '${log.respiratoryRate}/min', theme));
    if (log.appetite != null) items.add(_vitalItem('Appétit', log.appetite, theme));
    if (log.behavior != null) items.add(_vitalItem('Comportement', log.behavior, theme));

    if (items.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items,
    );
  }

  Widget _vitalItem(String label, String value, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(width: 4),
          Text(value, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          Expanded(child: Text(value, style: TextStyle(fontSize: 14, color: color))),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status, ThemeData theme) {
    final color = status == 'ADMITTED' ? Colors.green : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status, style: theme.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
    );
  }
}