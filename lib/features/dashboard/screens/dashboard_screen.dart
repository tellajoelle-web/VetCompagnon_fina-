/// Dashboard adaptatif selon le rôle utilisateur.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_routes.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              title: Text(
                'Bonjour, ${user.firstName ?? user.email.split('@').first}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colorScheme.primary, colorScheme.primaryContainer],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => context.push(AppRoutes.notifications),
              ),
              IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: () => context.push(AppRoutes.profile),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildRoleCards(context, user.role),
                const SizedBox(height: 24),
                Text('Accès rapides', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _buildQuickAccess(context, user.role),
                const SizedBox(height: 24),
                _buildRecentNotifications(context),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCards(BuildContext context, String role) {
    if (role == 'CLIENT') {
      return Column(
        children: [
          _buildStatCard(
            context,
            icon: Icons.pets,
            title: 'Mes animaux',
            value: '—',
            onTap: () => context.push(AppRoutes.animals),
          ),
          const SizedBox(height: 12),
          _buildStatCard(
            context,
            icon: Icons.calendar_today,
            title: 'Mes rendez-vous',
            value: '—',
            onTap: () => context.push(AppRoutes.appointments),
          ),
        ],
      );
    } else if (role == 'VET' || role == 'SUPERVISOR') {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.3,
        children: [
          _buildStatCard(
            context,
            icon: Icons.calendar_today,
            title: 'RDV du jour',
            value: '—',
            onTap: () => context.push(AppRoutes.appointments),
          ),
          _buildStatCard(
            context,
            icon: Icons.local_hospital,
            title: 'Hospitalisés',
            value: '—',
            onTap: () => context.push(AppRoutes.hospitalizations),
          ),
          _buildStatCard(
            context,
            icon: Icons.inventory_2,
            title: 'Alertes stock',
            value: '—',
            onTap: () => context.push(AppRoutes.inventory),
          ),
          _buildStatCard(
            context,
            icon: Icons.account_balance,
            title: 'Factures',
            value: '—',
            onTap: () => context.push(AppRoutes.accounting),
          ),
        ],
      );
    } else if (role == 'SUPPLIER') {
      return _buildStatCard(
        context,
        icon: Icons.shopping_cart,
        title: 'Commandes',
        value: '—',
        onTap: () {},
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildStatCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String value,
        VoidCallback? onTap,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAccess(BuildContext context, String role) {
    final items = <_QuickItem>[
      _QuickItem(Icons.pets, 'Animaux', AppRoutes.animals),
      _QuickItem(Icons.event, 'RDV', AppRoutes.appointments),
    ];
    if (role == 'VET' || role == 'SUPERVISOR') {
      items.addAll([
        _QuickItem(Icons.local_hospital, 'Hospitalisations', AppRoutes.hospitalizations),
        _QuickItem(Icons.account_balance, 'Comptabilité', AppRoutes.accounting),
        _QuickItem(Icons.inventory_2, 'Inventaire', AppRoutes.inventory),
        _QuickItem(Icons.groups, 'Staff', AppRoutes.staff),
      ]);
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items
          .map((i) => ActionChip(
        avatar: Icon(i.icon, size: 18),
        label: Text(i.label),
        onPressed: () => context.push(i.route),
      ))
          .toList(),
    );
  }

  Widget _buildRecentNotifications(BuildContext context) {
    final notif = context.watch<NotificationProvider>();
    final list = notif.notifications.take(3).toList();
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Notifications récentes',
                style: Theme.of(context).textTheme.titleMedium),
            TextButton(
              onPressed: () => context.push(AppRoutes.notifications),
              child: const Text('Voir tout'),
            ),
          ],
        ),
        if (list.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.notifications_none,
                        size: 48, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    const Text('Aucune notification'),
                  ],
                ),
              ),
            ),
          )
        else
          ...list.map((n) => Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: n.isRead
                    ? Colors.grey.shade200
                    : colorScheme.primaryContainer,
                child: Icon(Icons.notifications,
                    size: 20,
                    color: n.isRead
                        ? Colors.grey
                        : colorScheme.onPrimaryContainer),
              ),
              title: Text(n.title,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(n.body,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => notif.markAsRead(n.id),
            ),
          )),
      ],
    );
  }
}

class _QuickItem {
  final IconData icon;
  final String label;
  final String route;
  _QuickItem(this.icon, this.label, this.route);
}