import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:vetcompagnon/providers/auth_provider.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          _SettingsSection(
            title: 'Général',
            children: [
              ListTile(
                leading: const Icon(Icons.language, color: AppColors.primary),
                title: const Text('Langue'),
                subtitle: const Text('Langue de l\'application'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('Français'),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right, color: AppColors.textHint),
                  ],
                ),
                onTap: () {
                  // Informational only for now.
                },
              ),
              const _Divider(),
              ListTile(
                leading:
                    const Icon(Icons.notifications_active, color: AppColors.primary),
                title: const Text('Notifications'),
                subtitle: const Text('Recevoir les notifications'),
                trailing: Switch(
                  value: _notificationsEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (value) {
                    setState(() => _notificationsEnabled = value);
                  },
                ),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Application',
            children: [
              ListTile(
                leading:
                    const Icon(Icons.info_outline, color: AppColors.primary),
                title: const Text('Version'),
                trailing: const Text('1.0.0',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
              const _Divider(),
              ListTile(
                leading:
                    const Icon(Icons.assignment_outlined, color: AppColors.primary),
                title: const Text('À propos'),
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textHint),
                onTap: () => _showAboutDialog(context),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Compte',
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline, color: AppColors.primary),
                title: const Text('Profil'),
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textHint),
                onTap: () => context.go('/profile'),
              ),
              const _Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: Text(
                  'Déconnexion',
                  style: AppTextStyles.bodyLarge
                      ?.copyWith(color: AppColors.error),
                ),
                onTap: () => _confirmLogout(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AboutDialog(
          applicationName: 'VetCompagnon',
          applicationVersion: '1.0.0',
          applicationLegalese: '© 2026 VetCompagnon',
          applicationIcon: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.pets,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          children: const [
            SizedBox(height: 12),
            Text(
              'VetCompagnon est une application dédiée à la gestion '
              'vétérinaire et fournisseur. Connectez cliniques et '
              'fournisseurs en toute simplicité.',
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        context.go('/login');
      }
    }
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: AppTextStyles.labelMedium?.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 0.7,
      indent: 16,
      endIndent: 0,
      color: AppColors.outlineVariant,
    );
  }
}
