/// Écran Inventaire — Catalogue produits + Catégories + Alertes.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/inventory_model.dart';
import '../../../providers/inventory_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String? _categoryFilter;
  bool? _lowStockFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<InventoryProvider>();
      provider.loadItems();
      provider.loadCategories();
      provider.loadAlerts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventaire'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nouveau produit',
            onPressed: () {
              // TODO: Dialog création produit
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.download),
            tooltip: 'Importer',
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'reference',
                child: Text('Depuis catalogue'),
              ),
              const PopupMenuItem(
                value: 'bulk',
                child: Text('Import en masse'),
              ),
            ],
            onSelected: (value) {
              // TODO: Import logic
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Produits'),
            Tab(text: 'Catégories'),
            Tab(text: 'Alertes'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProductsTab(context),
          _buildCategoriesTab(context),
          _buildAlertsTab(context),
        ],
      ),
    );
  }

  // =========================================================================
  // Produits
  // =========================================================================

  Widget _buildProductsTab(BuildContext context) {
    final provider = context.watch<InventoryProvider>();

    return Column(
      children: [
        // Barre de recherche + filtres
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Rechercher un produit...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      provider.loadItems();
                    },
                  )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  provider.loadItems(search: value, category: _categoryFilter);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilterChip(
                    label: const Text('Stock bas'),
                    selected: _lowStockFilter == true,
                    onSelected: (selected) {
                      setState(() {
                        _lowStockFilter = selected ? true : null;
                      });
                      provider.loadItems(
                        search: _searchController.text,
                        lowStock: _lowStockFilter,
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _categoryFilter,
                      decoration: InputDecoration(
                        hintText: 'Toutes catégories',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Toutes')),
                        ...provider.categories.map(
                              (c) => DropdownMenuItem(value: c.id, child: Text(c.nameFr)),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _categoryFilter = value);
                        provider.loadItems(
                          search: _searchController.text,
                          category: value,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Liste produits
        Expanded(child: _buildProductsList(context, provider)),
      ],
    );
  }

  Widget _buildProductsList(BuildContext context, InventoryProvider provider) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 8),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () => provider.loadItems(),
        );
      case ViewState.success:
        if (provider.items.isEmpty) {
          return EmptyState(
            icon: Icons.inventory_2,
            title: 'Aucun produit',
            description: 'Ajoutez votre premier produit au stock.',
            actionLabel: 'Ajouter un produit',
            onAction: () {
              // TODO: Dialog création
            },
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadItems(),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.items.length,
            itemBuilder: (context, index) {
              final item = provider.items[index];
              return _buildProductCard(context, item);
            },
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildProductCard(BuildContext context, InventoryItemModel item) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLowStock = item.isLowStock;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isLowStock
              ? AppColors.error.withOpacity(0.1)
              : colorScheme.primaryContainer,
          child: Icon(
            Icons.inventory_2,
            color: isLowStock ? AppColors.error : colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.category ?? 'Sans catégorie'),
            if (item.expiryDate != null)
              Text(
                'Expire: ${item.expiryDate}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.warning,
                ),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${item.quantity} ${item.unit ?? ''}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isLowStock ? AppColors.error : null,
              ),
            ),
            if (item.salePrice != null)
              Text(
                '${item.salePrice} FCFA',
                style: theme.textTheme.bodySmall,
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
  // Catégories
  // =========================================================================

  Widget _buildCategoriesTab(BuildContext context) {
    final provider = context.watch<InventoryProvider>();

    if (provider.categories.isEmpty) {
      return const EmptyState(
        icon: Icons.category,
        title: 'Aucune catégorie',
        description: 'Les catégories seront chargées depuis l\'API.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.categories.length,
      itemBuilder: (context, index) {
        final category = provider.categories[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: const Icon(Icons.category),
            ),
            title: Text(category.nameFr),
            subtitle: Text(category.nameEn),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() => _categoryFilter = category.id);
              _tabController.animateTo(0);
              provider.loadItems(category: category.id);
            },
          ),
        );
      },
    );
  }

  // =========================================================================
  // Alertes
  // =========================================================================

  Widget _buildAlertsTab(BuildContext context) {
    final provider = context.watch<InventoryProvider>();
    final alerts = provider.alerts;

    if (alerts == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (alerts.lowStock.isEmpty && alerts.expiringSoon.isEmpty) {
      return const EmptyState(
        icon: Icons.check_circle_outline,
        title: 'Aucune alerte',
        description: 'Votre stock est en bon état.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadAlerts(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (alerts.lowStock.isNotEmpty) ...[
            Text(
              'Stock bas (${alerts.lowStock.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 12),
            ...alerts.lowStock.map((a) => _buildAlertCard(context, a, isLowStock: true)),
            const SizedBox(height: 24),
          ],
          if (alerts.expiringSoon.isNotEmpty) ...[
            Text(
              'Péremption proche (${alerts.expiringSoon.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.warning,
              ),
            ),
            const SizedBox(height: 12),
            ...alerts.expiringSoon.map((a) => _buildAlertCard(context, a, isLowStock: false)),
          ],
        ],
      ),
    );
  }

  Widget _buildAlertCard(
      BuildContext context,
      StockAlertModel alert, {
        required bool isLowStock,
      }) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isLowStock
          ? AppColors.error.withOpacity(0.05)
          : AppColors.warning.withOpacity(0.05),
      child: ListTile(
        leading: Icon(
          isLowStock ? Icons.inventory_2 : Icons.timer,
          color: isLowStock ? AppColors.error : AppColors.warning,
        ),
        title: Text(alert.name),
        subtitle: isLowStock
            ? Text('Quantité: ${alert.quantity} ${alert.unit ?? ''}')
            : Text(
          'Expire dans ${alert.daysUntilExpiry ?? '?'} jours',
          style: TextStyle(color: AppColors.warning),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}