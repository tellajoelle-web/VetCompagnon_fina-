import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/money_utils.dart';
import 'package:vetcompagnon/data/models/inventory_model.dart';
import 'package:vetcompagnon/providers/inventory_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';
import 'package:vetcompagnon/shared/widgets/empty_state.dart';
import 'package:vetcompagnon/shared/widgets/skeleton_loader.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<InventoryProvider>();
      p.loadItems();
      p.loadCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Stock'),
          bottom: const TabBar(tabs: [Tab(text: 'Produits'), Tab(text: 'Ventes')]),
          actions: [
            IconButton(icon: const Icon(Icons.add), onPressed: () => _showCreateDialog()),
          ],
        ),
        body: TabBarView(
          children: [
            _ProductsTab(provider: provider),
            _SalesTab(provider: provider),
          ],
        ),
      ),
    );
  }

  void _showCreateDialog() {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final thresholdCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'boîte');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouveau produit'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(label: 'Nom', hint: 'Nom du produit', controller: nameCtrl),
              const SizedBox(height: 12),
              AppTextField(label: 'Quantité initiale', hint: 'Qté', controller: qtyCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              AppTextField(label: 'Prix de vente (FCFA)', hint: 'Prix', controller: priceCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              AppTextField(label: 'Seuil d\'alerte', hint: 'Seuil', controller: thresholdCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              AppTextField(label: 'Unité', hint: 'Unité', controller: unitCtrl),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              final p = context.read<InventoryProvider>();
              final ok = await p.createItem({
                'name': nameCtrl.text.trim(),
                'initial_quantity': double.tryParse(qtyCtrl.text) ?? 0,
                if (priceCtrl.text.isNotEmpty) 'sale_price': double.tryParse(priceCtrl.text),
                if (thresholdCtrl.text.isNotEmpty) 'alert_threshold': double.tryParse(thresholdCtrl.text),
                'unit': unitCtrl.text.trim(),
              });
              if (mounted) AppSnackbars.success(context, ok ? 'Produit ajouté' : 'Erreur');
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}

class _ProductsTab extends StatelessWidget {
  const _ProductsTab({required this.provider});
  final InventoryProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading && provider.items.isEmpty) {
      return ListView(children: List.generate(8, (_) => const SkeletonListItem()));
    }
    if (provider.items.isEmpty) {
      return const EmptyState(icon: Icons.inventory_2_outlined, title: 'Aucun produit', subtitle: 'Ajoutez des produits au stock');
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Rechercher',
              hintText: 'Nom du produit...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (v) { provider.setSearchQuery(v); provider.loadItems(); },
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => provider.loadItems(),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: provider.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = provider.items[index];
                return _ItemCard(item: item).animate().fadeIn(delay: Duration(milliseconds: index * 30));
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item});
  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        title: Text(item.name, style: AppTextStyles.bodyMedium),
        subtitle: Text(
          '${item.quantity} ${item.unit ?? ''}${item.isLowStock ? ' • STOCK BAS' : ''}',
          style: AppTextStyles.bodySmall.copyWith(
            color: item.isLowStock ? AppColors.statusUrgent : AppColors.textSecondary,
          ),
        ),
        trailing: item.salePrice != null
            ? Text(MoneyUtils.formatMoney(item.salePrice!), style: AppTextStyles.bodySmall)
            : null,
        children: [
          if (item.description != null) ListTile(dense: true, title: Text(item.description!)),
          if (item.expiryDate != null) ListTile(dense: true, title: Text('Péremption: ${item.expiryDate}')),
          ButtonBar(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: const Text('Ajuster'),
                onPressed: () => _showAdjustDialog(context),
              ),
              TextButton.icon(
                icon: const Icon(Icons.archive, size: 18),
                label: const Text('Archiver'),
                onPressed: () async {
                  await context.read<InventoryProvider>().archiveItem(item.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAdjustDialog(BuildContext context) {
    final qtyCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajustement de stock'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(label: 'Quantité', hint: 'Quantité', controller: qtyCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            const Text('Type:'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _doAdjust(context, ctx, 'IN', double.tryParse(qtyCtrl.text) ?? 0, 'PURCHASE'),
                  child: const Text('Entrée'),
                ),
                ElevatedButton(
                  onPressed: () => _doAdjust(context, ctx, 'OUT', double.tryParse(qtyCtrl.text) ?? 0, 'INTERNAL_USE'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusUrgent),
                  child: const Text('Sortie'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _doAdjust(BuildContext context, BuildContext dialogCtx, String type, double qty, String reason) async {
    Navigator.pop(dialogCtx);
    if (qty <= 0) return;
    final ok = await context.read<InventoryProvider>().adjustStock(
      item.id,
      movementType: type,
      quantity: qty,
      reason: reason,
    );
    if (context.mounted) AppSnackbars.success(context, ok ? 'Stock ajusté' : 'Erreur');
  }
}

class _SalesTab extends StatelessWidget {
  const _SalesTab({required this.provider});
  final InventoryProvider provider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(
            text: 'Enregistrer une vente',
            onPressed: () => _showSaleDialog(context),
            icon: Icons.point_of_sale,
          ),
        ),
        FutureBuilder(
          future: provider.loadSales(),
          builder: (context, _) {
            if (provider.sales.isEmpty) {
              return const Expanded(child: EmptyState(icon: Icons.receipt_long_outlined, title: 'Aucune vente', subtitle: 'Enregistrez vos ventes ici'));
            }
            return Expanded(
              child: ListView.builder(
                itemCount: provider.sales.length,
                itemBuilder: (context, index) {
                  final s = provider.sales[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: ListTile(
                      title: Text(s.itemName ?? 'Produit'),
                      subtitle: Text('Qté: ${s.quantitySold} • ${MoneyUtils.formatMoney(s.amountPaid)}'),
                      trailing: s.hasAnomalyFlag
                          ? const Icon(Icons.warning, color: AppColors.statusUrgent, size: 20)
                          : null,
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  void _showSaleDialog(BuildContext context) {
    final qtyCtrl = TextEditingController(text: '1');
    final amountCtrl = TextEditingController();
    String? selectedItemId;
    final items = provider.items;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Nouvelle vente'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Produit', border: OutlineInputBorder()),
                value: selectedItemId,
                items: items.map((i) => DropdownMenuItem(value: i.id, child: Text(i.name))).toList(),
                onChanged: (v) => setState(() {
                  selectedItemId = v;
                  final item = items.firstWhere((i) => i.id == v);
                  amountCtrl.text = item.salePrice?.toStringAsFixed(0) ?? '';
                }),
              ),
              const SizedBox(height: 12),
              AppTextField(label: 'Quantité', hint: 'Qté', controller: qtyCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              AppTextField(label: 'Montant (FCFA)', hint: 'Montant', controller: amountCtrl, keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            TextButton(
              onPressed: () async {
                if (selectedItemId == null) return;
                Navigator.pop(ctx);
                final ok = await provider.recordSale(
                  itemId: selectedItemId!,
                  quantitySold: double.tryParse(qtyCtrl.text) ?? 1,
                  amountPaid: double.tryParse(amountCtrl.text) ?? 0,
                );
                if (context.mounted) AppSnackbars.success(context, ok ? 'Vente enregistrée' : 'Erreur');
              },
              child: const Text('Vendre'),
            ),
          ],
        ),
      ),
    );
  }
}
