import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/money_utils.dart';
import 'package:vetcompagnon/data/models/accounting_model.dart';
import 'package:vetcompagnon/providers/accounting_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';
import 'package:vetcompagnon/shared/widgets/empty_state.dart';
import 'package:vetcompagnon/shared/widgets/skeleton_loader.dart';

class AccountingScreen extends StatefulWidget {
  const AccountingScreen({super.key});

  @override
  State<AccountingScreen> createState() => _AccountingScreenState();
}

class _AccountingScreenState extends State<AccountingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<AccountingProvider>();
      p.loadDashboard();
      p.loadDocuments();
      p.loadExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AccountingProvider>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Comptabilité'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Tableau de bord'),
            Tab(text: 'Documents'),
            Tab(text: 'Dépenses'),
          ]),
        ),
        body: TabBarView(
          children: [
            _DashboardTab(provider: provider),
            _DocumentsTab(provider: provider),
            _ExpensesTab(provider: provider),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({required this.provider});
  final AccountingProvider provider;

  @override
  Widget build(BuildContext context) {
    final dash = provider.dashboard;
    if (dash == null) return const Center(child: CircularProgressIndicator());

    final stats = dash['stats'] as Map<String, dynamic>? ?? {};
    final revenue = (stats['revenue'] as num?)?.toDouble() ?? 0;
    final expenses = (stats['expenses'] as num?)?.toDouble() ?? 0;
    final netBalance = (stats['net_balance'] as num?)?.toDouble() ?? 0;
    final pendingInvoices = (stats['pending_invoices_amount'] as num?)?.toDouble() ?? 0;
    final unpaidCount = stats['unpaid_invoices_count'] ?? 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _StatCard(label: 'Revenus', value: MoneyUtils.formatMoney(revenue), color: AppColors.statusActive, icon: Icons.trending_up),
        const SizedBox(height: 12),
        _StatCard(label: 'Dépenses', value: MoneyUtils.formatMoney(expenses), color: AppColors.statusUrgent, icon: Icons.trending_down),
        const SizedBox(height: 12),
        _StatCard(label: 'Solde net', value: MoneyUtils.formatMoney(netBalance), color: AppColors.primary, icon: Icons.account_balance),
        const SizedBox(height: 12),
        _StatCard(label: 'Factures en attente', value: '${unpaidCount} (${MoneyUtils.formatMoney(pendingInvoices)})', color: AppColors.statusPending, icon: Icons.receipt),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.color, required this.icon});
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                  Text(value, style: AppTextStyles.titleLarge.copyWith(color: color)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentsTab extends StatelessWidget {
  const _DocumentsTab({required this.provider});
  final AccountingProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading && provider.documents.isEmpty) {
      return ListView(children: List.generate(6, (_) => const SkeletonListItem()));
    }
    if (provider.documents.isEmpty) {
      return const EmptyState(icon: Icons.receipt_outlined, title: 'Aucun document', subtitle: 'Créez une facture ou un devis');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.documents.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final doc = provider.documents[index];
        return _DocCard(doc: doc).animate().fadeIn(delay: Duration(milliseconds: index * 30));
      },
    );
  }
}

class _DocCard extends StatelessWidget {
  const _DocCard({required this.doc});
  final AccountingDocument doc;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        title: Text('${doc.typeLabel} ${doc.number}', style: AppTextStyles.bodyMedium),
        subtitle: Text(
          '${doc.client?.name ?? '—'} • ${doc.formattedTotal}',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: doc.statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
          child: Text(doc.statusLabel, style: AppTextStyles.labelSmall.copyWith(color: doc.statusColor)),
        ),
        children: [
          if (doc.notes != null) ListTile(dense: true, title: Text(doc.notes!)),
          if (doc.amountDue > 0) ListTile(dense: true, title: Text('Reste à payer: ${MoneyUtils.formatMoney(doc.amountDue)}')),
          ButtonBar(
            children: [
              if (doc.documentStatus == 'DRAFT')
                TextButton(
                  onPressed: () async {
                    final ok = await context.read<AccountingProvider>().validateDocument(doc.id);
                    if (context.mounted) AppSnackbars.success(context, ok ? 'Document validé' : 'Erreur');
                  },
                  child: const Text('Valider'),
                ),
              if (doc.documentStatus == 'VALIDATED' && doc.amountDue > 0)
                TextButton(
                  onPressed: () => _showPaymentDialog(context, doc),
                  child: const Text('Encaisser'),
                ),
              if (doc.documentStatus != 'CANCELLED' && doc.documentStatus != 'PAID')
                TextButton(
                  onPressed: () => _showCancelDialog(context, doc),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Annuler'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(BuildContext context, AccountingDocument doc) {
    final amountCtrl = TextEditingController(text: doc.amountDue.toStringAsFixed(0));
    final method = ValueNotifier<String>('CASH');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Encaisser un paiement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(label: 'Montant (FCFA)', hint: 'Montant', controller: amountCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            ValueListenableBuilder(
              valueListenable: method,
              builder: (_, val, __) => DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Méthode', border: OutlineInputBorder()),
                value: val,
                items: const [
                  DropdownMenuItem(value: 'CASH', child: Text('Espèces')),
                  DropdownMenuItem(value: 'CARD', child: Text('Carte')),
                  DropdownMenuItem(value: 'TRANSFER', child: Text('Virement')),
                  DropdownMenuItem(value: 'MOBILE_MONEY', child: Text('Mobile Money')),
                ],
                onChanged: (v) => method.value = v ?? 'CASH',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await context.read<AccountingProvider>().recordPayment(
                doc.id,
                double.tryParse(amountCtrl.text) ?? 0,
                method.value,
              );
              if (context.mounted) AppSnackbars.success(context, ok ? 'Paiement enregistré' : 'Erreur');
            },
            child: const Text('Encaisser'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context, AccountingDocument doc) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler le document'),
        content: AppTextField(label: 'Motif d\'annulation', hint: 'Motif', controller: reasonCtrl, maxLines: 2),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Retour')),
          TextButton(
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              final ok = await context.read<AccountingProvider>().cancelDocument(doc.id, reasonCtrl.text.trim());
              if (context.mounted) AppSnackbars.success(context, ok ? 'Document annulé' : 'Erreur');
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}

class _ExpensesTab extends StatelessWidget {
  const _ExpensesTab({required this.provider});
  final AccountingProvider provider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(text: 'Nouvelle dépense', onPressed: () => _showExpenseDialog(context), icon: Icons.add),
        ),
        Expanded(
          child: provider.expenses.isEmpty
              ? const EmptyState(icon: Icons.money_off_outlined, title: 'Aucune dépense', subtitle: 'Enregistrez vos dépenses de clinique')
              : ListView.builder(
                  itemCount: provider.expenses.length,
                  itemBuilder: (context, index) {
                    final e = provider.expenses[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(e.description ?? e.categoryLabel),
                        subtitle: Text('${e.categoryLabel} • ${e.statusLabel}'),
                        trailing: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(MoneyUtils.formatMoney(e.amount), style: AppTextStyles.bodyMedium),
                            if (e.supplierName != null)
                              Text(e.supplierName!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showExpenseDialog(BuildContext context) {
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final supplierCtrl = TextEditingController();
    final category = ValueNotifier<String>('SUPPLIES');
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Nouvelle dépense'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(label: 'Montant (FCFA)', hint: 'Montant', controller: amountCtrl, keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Catégorie', border: OutlineInputBorder()),
                  value: category.value,
                  items: const [
                    DropdownMenuItem(value: 'SUPPLIES', child: Text('Fournitures')),
                    DropdownMenuItem(value: 'EQUIPMENT', child: Text('Équipement')),
                    DropdownMenuItem(value: 'MEDICATIONS', child: Text('Médicaments')),
                    DropdownMenuItem(value: 'MAINTENANCE', child: Text('Maintenance')),
                    DropdownMenuItem(value: 'TRANSPORT', child: Text('Transport')),
                    DropdownMenuItem(value: 'OTHER', child: Text('Autre')),
                  ],
                  onChanged: (v) => category.value = v ?? 'SUPPLIES',
                ),
                const SizedBox(height: 12),
                AppTextField(label: 'Description', hint: 'Description', controller: descCtrl),
                const SizedBox(height: 12),
                AppTextField(label: 'Fournisseur', hint: 'Nom du fournisseur', controller: supplierCtrl),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final ok = await provider.createExpense({
                  'amount': double.tryParse(amountCtrl.text) ?? 0,
                  'category': category.value,
                  'status': 'PAID',
                  'description': descCtrl.text.trim(),
                  if (supplierCtrl.text.isNotEmpty) 'supplier_name': supplierCtrl.text.trim(),
                  'expense_date': DateTime.now().toIso8601String().split('T')[0],
                  'payment_method': 'CASH',
                });
                if (context.mounted) AppSnackbars.success(context, ok ? 'Dépense enregistrée' : 'Erreur');
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
