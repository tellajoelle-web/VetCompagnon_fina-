/// Écran Notifications — Liste in-app + Campagnes (2 onglets).
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/notification_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/skeleton_loader.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<NotificationProvider>();
      provider.loadNotifications();
      provider.loadCampaigns();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handleMarkAllAsRead() async {
    await context.read<NotificationProvider>().markAllAsRead();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Toutes les notifications marquées lues')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (provider.unreadCount > 0)
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: 'Tout marquer comme lu',
              onPressed: _handleMarkAllAsRead,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Notifications'),
                  if (provider.unreadCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${provider.unreadCount}',
                        style: TextStyle(
                          color: theme.colorScheme.onError,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Tab(text: 'Campagnes'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNotificationsTab(context, provider),
          _buildCampaignsTab(context, provider),
        ],
      ),
    );
  }

  Widget _buildNotificationsTab(
      BuildContext context,
      NotificationProvider provider,
      ) {
    switch (provider.listState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 8),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.listFailure?.message,
          onRetry: () => provider.loadNotifications(),
        );
      case ViewState.success:
        if (provider.notifications.isEmpty) {
          return EmptyState.notifications();
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadNotifications(),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: provider.notifications.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notif = provider.notifications[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: notif.isRead
                      ? Colors.grey.shade200
                      : Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    _getNotificationIcon(notif.eventType),
                    color: notif.isRead
                        ? Colors.grey
                        : Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                title: Text(
                  notif.title,
                  style: TextStyle(
                    fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notif.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(notif.createdAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                trailing: notif.isRead
                    ? null
                    : Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                onTap: () => provider.markAsRead(notif.id),
              );
            },
          ),
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCampaignsTab(
      BuildContext context,
      NotificationProvider provider,
      ) {
    switch (provider.campaignsState) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: ListSkeleton(itemCount: 5),
        );
      case ViewState.error:
        return ErrorState.generic(
          message: provider.campaignsFailure?.message,
          onRetry: () => provider.loadCampaigns(),
        );
      case ViewState.success:
        if (provider.campaigns.isEmpty) {
          return const EmptyState(
            icon: Icons.campaign,
            title: 'Aucune campagne',
            description: 'Aucune campagne active pour le moment.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.campaigns.length,
          itemBuilder: (context, index) {
            final campaign = provider.campaigns[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (campaign.imageUrl != null)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: Image.network(
                        campaign.imageUrl!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 180,
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.image_not_supported, size: 48),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campaign.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(campaign.description),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.people,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${campaign.recipientsCount} destinataires',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      case ViewState.initial:
        return const SizedBox.shrink();
    }
  }

  IconData _getNotificationIcon(String eventType) {
    switch (eventType) {
      case 'APPOINTMENT_CONFIRMED':
      case 'APPOINTMENT_MODIFIED':
      case 'APPOINTMENT_REMINDER':
        return Icons.event;
      case 'APPOINTMENT_CANCELED':
      case 'APPOINTMENT_COMPLETED':
        return Icons.event_available;
      case 'VACCINE_REMINDER':
        return Icons.vaccines;
      case 'SIGNALEMENT_RECEIVED':
      case 'APPOINTMENT_PROPOSAL_SENT':
        return Icons.report_problem;
      case 'STOCK_LOW_ALERT':
      case 'STOCK_EXPIRY_ALERT':
        return Icons.inventory_2;
      case 'CAMPAIGN_RECEIVED':
        return Icons.campaign;
      default:
        return Icons.notifications;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inHours < 1) return 'Il y a ${diff.inMinutes} min';
    if (diff.inDays < 1) return 'Il y a ${diff.inHours}h';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays}j';
    return '${date.day}/${date.month}/${date.year}';
  }
}