/// Écran Comptabilité — Dashboard + Factures/Devis + Dépenses.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/accounting_model.dart';
import '../../../providers/accounting_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class AccountingScreen extends StatefulWidget {
  const AccountingScreen({super.key});

  @override
  State<AccountingScreen> createState() => _AccountingScreenState();
}

class _AccountingScreenState extends State<AccountingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AccountingProvider>();
      provider.loadDashboard();
      provider.loadDocuments();
      provider.loadExpenses();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comptabilité'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Exporter CSV',
            onPressed: () => _handleExport(),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nouveau document',
            onPressed: () {
              // TODO: Dialog création document
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Dashboard'),
            Tab(text: 'Documents'),
            Tab(text: 'Dépenses'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDashboardTab(context),
          _buildDocumentsTab(context),
          _buildExpensesTab(context),
        ],
      ),
    );
  }

  // =========================================================================
  // Dashboard
  // =========================================================================

  Widget _buildDashboardTab(BuildContext context) {
    final provider = context.watch<AccountingProvider>();

    switch (provider.dashboardState) {
      case ViewState.loading:
        return const DashboardSkeleton();
      case ViewState.error:
        return ErrorState.generic(
          message: provider.dashboardFailure?.message,
          onRetry: () => provider.loadDashboard(),
        );
      case ViewState.success:
        final dashboard = provider.dashboard;
        if (dashboard == null) return const SizedBox.shrink();
        return _buildDashboardContent(context, dashboard);
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDashboardContent(
      BuildContext context, AccountingDashboardModel dashboard) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final stats = dashboard.stats;

    return RefreshIndicator(
      onRefresh: () => provider.loadDashboard(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KPI Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildKpiCard(
                context,
                title: 'Chiffre d\'affaires',
                value: _formatMoney(stats.revenue),
                icon: Icons.trending_up,
                color: AppColors.success,
              ),
              _buildKpiCard(
                context,
                title: 'Dépenses',
                value: _formatMoney(stats.expenses),
                icon: Icons.trending_down,
                color: AppColors.error,
              ),
              _buildKpiCard(
                context,
                title: 'Solde net',
                value: _formatMoney(stats.netBalance),
                icon: Icons.account_balance_wallet,
                color: colorScheme.primary,
              ),
              _buildKpiCard(
                context,
                title: 'Impayés',
                value: '${stats.unpaidInvoicesCount}',
                subtitle: _formatMoney(stats.pendingInvoicesAmount),
                icon: Icons.warning_amber,
                color: AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Répartition CA par source
          Text(
            'Répartition du CA',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSourceRow(
                      context, 'Manuel', stats.revenueBySource.manual),
                  _buildSourceRow(context, 'Actes médicaux',
                      stats.revenueBySource.medicalAct),
                  _buildSourceRow(context, 'Ordonnances',
                      stats.revenueBySource.prescription),
                  _buildSourceRow(context, 'Ventes comptoir',
                      stats.revenueBySource.pharmacySale),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Documents récents
          Text(
            'Documents récents',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (dashboard.recentDocuments.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Aucun document récent')),
              ),
            )
          else
            ...dashboard.recentDocuments.map(
                  (doc) => _buildDocumentSummaryCard(context, doc),
            ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(
      BuildContext context, {
        required String title,
        required String value,
        String? subtitle,
        required IconData icon,
        required Color color,
      }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceRow(BuildContext context, String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            _formatMoney(amount),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentSummaryCard(
      BuildContext context, AccountingDocumentSummaryModel doc) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusColor = _getDocumentStatusColor(doc.documentStatus);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Icon(
            doc.documentType == 'INVOICE' ? Icons.receipt : Icons.description,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(doc.number),
        subtitle: Text(
          doc.client?.displayName ?? 'Client anonyme',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatMoney(doc.totalAmount),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                doc.documentStatus,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        onTap: () {
          // TODO: Navigation vers détail
        },
      ),
    );
  }

  // =========================================================================
  // Documents
  // =========================================================================

  Widget _buildDocumentsTab(BuildContext context) {
    final provider = context.watch<AccountingProvider>();

    switch (provider.documentsState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 8),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.documentsFailure?.message,
          onRetry: () => provider.loadDocuments(),
        );
      case ViewState.success:
        if (provider.documents.isEmpty) {
          return EmptyState(
            icon: Icons.receipt_long,
            title: 'Aucun document',
            description: 'Créez votre première facture ou devis.',
            actionLabel: 'Nouveau document',
            onAction: () {
              // TODO: Dialog création
            },
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadDocuments(refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.documents.length,
            itemBuilder: (context, index) {
              final doc = provider.documents[index];
              return _buildDocumentSummaryCard(context, doc);
            },
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  // =========================================================================
  // Dépenses
  // =========================================================================

  Widget _buildExpensesTab(BuildContext context) {
    final provider = context.watch<AccountingProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () {
              // TODO: Dialog création dépense
            },
            icon: const Icon(Icons.add),
            label: const Text('Nouvelle dépense'),
          ),
        ),
        Expanded(child: _buildExpensesList(context, provider)),
      ],
    );
  }

  Widget _buildExpensesList(
      BuildContext context, AccountingProvider provider) {
    switch (provider.expensesState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 5),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.expensesFailure?.message,
          onRetry: () => provider.loadExpenses(),
        );
      case ViewState.success:
        if (provider.expenses.isEmpty) {
          return EmptyState(
            icon: Icons.money_off,
            title: 'Aucune dépense',
            description: 'Enregistrez votre première dépense.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadExpenses(refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.expenses.length,
            itemBuilder: (context, index) {
              final expense = provider.expenses[index];
              return _buildExpenseCard(context, expense);
            },
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildExpenseCard(BuildContext context, ClinicExpenseModel expense) {
    final theme = Theme.of(context);
    final statusColor = _getExpenseStatusColor(expense.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.1),
          child: Icon(
            _getExpenseIcon(expense.category),
            color: statusColor,
          ),
        ),
        title: Text(expense.description, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${expense.category} • ${expense.expenseDate}'),
            if (expense.supplierName != null)
              Text(
                'Fournisseur: ${expense.supplierName}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatMoney(expense.amount),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                expense.status,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  AccountingProvider get provider => context.read<AccountingProvider>();

  Future<void> _handleExport() async {
    final provider = context.read<AccountingProvider>();
    final bytes = await provider.exportCsv();
    if (!mounted) return;

    if (bytes != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Export CSV généré avec succès')),
      );
    } else if (provider.actionFailure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.actionFailure!.message)),
      );
    }
  }

  String _formatMoney(double amount) {
    return '${amount.toStringAsFixed(0)} FCFA';
  }

  Color _getDocumentStatusColor(String status) {
    switch (status) {
      case 'DRAFT':
        return Colors.grey;
      case 'VALIDATED':
        return Colors.blue;
      case 'PAID':
        return AppColors.success;
      case 'CANCELLED':
        return AppColors.error;
      default:
        return Colors.grey;
    }
  }

  Color _getExpenseStatusColor(String status) {
    switch (status) {
      case 'PAID':
        return AppColors.success;
      case 'PENDING':
        return Colors.orange;
      case 'PARTIAL':
        return Colors.blue;
      case 'OVERDUE':
        return AppColors.error;
      default:
        return Colors.grey;
    }
  }

  IconData _getExpenseIcon(String category) {
    switch (category) {
      case 'TRANSPORT':
        return Icons.local_shipping;
      case 'SUPPLIES':
        return Icons.inventory;
      case 'EQUIPMENT':
        return Icons.build;
      case 'PERSONNEL':
        return Icons.people;
      case 'MEDICATIONS':
        return Icons.medical_services;
      case 'MAINTENANCE':
        return Icons.handyman;
      case 'TRAINING':
        return Icons.school;
      default:
        return Icons.category;
    }
  }
}