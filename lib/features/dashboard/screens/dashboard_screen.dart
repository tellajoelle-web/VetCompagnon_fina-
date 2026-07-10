import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/providers/animal_provider.dart';
import 'package:vetcompagnon/providers/auth_provider.dart';
import 'package:vetcompagnon/providers/notification_provider.dart';

/// Tableau de bord principal de la clinique.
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
      final animals = context.read<AnimalProvider>();
      final notifs = context.read<NotificationProvider>();
      if (animals.animals.isEmpty) animals.refresh();
      if (notifs.notifications.isEmpty) notifs.loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final notif = context.watch<NotificationProvider>();
    final animals = context.watch<AnimalProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('VetCompagnon'),
        actions: [
          _NotificationBell(unreadCount: notif.unreadCount),
          const SizedBox(width: 4),
          _ProfileMenu(user: user, onLogout: () => _confirmLogout(context, auth)),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            animals.refresh(),
            notif.loadNotifications(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _WelcomeHeader(user: user),
            const SizedBox(height: 20),
            _QuickStatsGrid(
              animalCount: animals.animals.length,
              unreadCount: notif.unreadCount,
            ),
            const SizedBox(height: 24),
            Text('Accès rapide', style: AppTextStyles.titleMedium),
            const SizedBox(height: 12),
            _QuickActions(),
            const SizedBox(height: 24),
            if (animals.animals.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Animaux récents', style: AppTextStyles.titleMedium),
                  TextButton(
                    onPressed: () => context.push('/animals'),
                    child: const Text('Voir tout'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _RecentAnimals(animals: animals.animals.take(5).toList()),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/animals/create'),
        icon: const Icon(Icons.add),
        label: const Text('Nouvel animal'),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }
}

// ─── Widgets privés ──────────────────────────────────────────────────────────

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.unreadCount});
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Stack(
        children: [
          const Icon(Icons.notifications_outlined),
          if (unreadCount > 0)
            Positioned(
              right: 0, top: 0,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.statusUrgent,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  unreadCount > 9 ? '9+' : '$unreadCount',
                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      onPressed: () => context.push('/notifications'),
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({required this.user, required this.onLogout});
  final dynamic user; // UserModel
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'profile': context.push('/profile'); break;
          case 'settings': context.push('/settings'); break;
          case 'logout': onLogout(); break;
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'profile', child: Text('Mon profil')),
        PopupMenuItem(value: 'settings', child: Text('Paramètres')),
        PopupMenuDivider(),
        PopupMenuItem(value: 'logout', child: Text('Déconnexion', style: TextStyle(color: AppColors.error))),
      ],
      child: CircleAvatar(
        backgroundColor: AppColors.primaryContainer,
        child: Text(
          (user?.displayName?.isNotEmpty ?? false)
              ? user.displayName.substring(0, 1).toUpperCase()
              : '?',
          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.user});
  final dynamic user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, Dr. ${user?.lastName ?? ""}',
                    style: AppTextStyles.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppDateUtils.formatDate(DateTime.now()),
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.pets, size: 40, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _QuickStatsGrid extends StatelessWidget {
  const _QuickStatsGrid({required this.animalCount, required this.unreadCount});
  final int animalCount;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _StatCard(icon: Icons.pets, label: 'Animaux', value: '$animalCount', color: AppColors.primary),
        _StatCard(icon: Icons.notifications, label: 'Notifications', value: '$unreadCount', color: AppColors.info),
        _StatCard(icon: Icons.calendar_today, label: 'RDV aujourd\'hui', value: '—', color: AppColors.warning),
        _StatCard(icon: Icons.inventory_2, label: 'Alertes stock', value: '—', color: AppColors.statusUrgent),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 8),
                Expanded(child: Text(label, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary))),
              ],
            ),
            Text(value, style: AppTextStyles.headlineSmall.copyWith(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionItem(icon: Icons.pets, label: 'Animaux', route: '/animals', color: AppColors.primary),
      _ActionItem(icon: Icons.calendar_today, label: 'Agenda', route: '/appointments', color: AppColors.info),
      _ActionItem(icon: Icons.report_outlined, label: 'Signalements', route: '/signalements', color: AppColors.statusUrgent),
      _ActionItem(icon: Icons.local_hospital, label: 'Hospitalisations', route: '/hospitalizations', color: AppColors.statusInProgress),
      _ActionItem(icon: Icons.inventory_2, label: 'Stock', route: '/inventory', color: AppColors.warning),
      _ActionItem(icon: Icons.account_balance, label: 'Comptabilité', route: '/accounting', color: AppColors.secondary),
      _ActionItem(icon: Icons.people, label: 'Personnel', route: '/staff', color: AppColors.primaryContainer),
      _ActionItem(icon: Icons.notifications, label: 'Notifications', route: '/notifications', color: AppColors.info),
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 0.9,
      children: actions.map((a) => a.build(context)).toList(),
    );
  }
}

class _ActionItem {
  const _ActionItem({required this.icon, required this.label, required this.route, required this.color});
  final IconData icon;
  final String label;
  final String route;
  final Color color;

  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.labelSmall,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentAnimals extends StatelessWidget {
  const _RecentAnimals({required this.animals});
  final List<dynamic> animals;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: animals.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final a = animals[index];
          return GestureDetector(
            onTap: () => context.push('/animals/${a.id}'),
            child: Card(
              child: Container(
                width: 160,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primaryContainer,
                          child: const Icon(Icons.pets, size: 16, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            a.name ?? '',
                            style: AppTextStyles.titleSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${a.breed?.name ?? "—"} • ${a.age ?? "—"}',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
