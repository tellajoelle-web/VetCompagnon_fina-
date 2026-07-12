/// Écran Paramètres.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../shared/feedback/snackbars.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ThemeMode _themeMode = ThemeMode.system;

  Future<void> _handleChangeTheme(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    AppSnackbars.success(context, 'Thème mis à jour');
  }

  Future<void> _handleSetupPin() async {
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => _PinSetupDialog(),
    );
    if (pin != null && mounted) {
      final success = await context.read<AuthProvider>().setupPin(pin);
      if (!mounted) return;
      if (success) {
        AppSnackbars.success(context, 'PIN configuré');
      } else {
        AppSnackbars.error(
            context, context.read<AuthProvider>().failure?.message ?? 'Erreur');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final requiresPin = user != null && !user.isClient;

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          _buildSection(context, title: 'Apparence', children: [
            RadioListTile<ThemeMode>(
              title: const Text('Système'),
              value: ThemeMode.system,
              groupValue: _themeMode,
              onChanged: (v) => _handleChangeTheme(v!),
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Clair'),
              value: ThemeMode.light,
              groupValue: _themeMode,
              onChanged: (v) => _handleChangeTheme(v!),
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Sombre'),
              value: ThemeMode.dark,
              groupValue: _themeMode,
              onChanged: (v) => _handleChangeTheme(v!),
            ),
          ]),
          if (requiresPin)
            _buildSection(context, title: 'Sécurité', children: [
              ListTile(
                leading: const Icon(Icons.pin_outlined),
                title: Text(user?.isPinSet == true
                    ? 'Modifier le PIN'
                    : 'Configurer le PIN'),
                subtitle: const Text('Code à 4 chiffres pour les modules financiers'),
                trailing: user?.isPinSet == true
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.chevron_right),
                onTap: _handleSetupPin,
              ),
            ]),
          _buildSection(context, title: 'À propos', children: [
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Version'),
              subtitle: Text('1.0.0+1'),
            ),
            const ListTile(
              leading: Icon(Icons.policy_outlined),
              title: Text('Politique de confidentialité'),
              trailing: Icon(Icons.chevron_right),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context,
      {required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(title.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold)),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _PinSetupDialog extends StatefulWidget {
  @override
  State<_PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends State<_PinSetupDialog> {
  final _controller = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Configurer le PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'PIN (4 chiffres)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirmer le PIN',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            if (_controller.text.length != 4) {
              AppSnackbars.error(context, 'Le PIN doit contenir 4 chiffres');
              return;
            }
            if (_controller.text != _confirmController.text) {
              AppSnackbars.error(context, 'Les PIN ne correspondent pas');
              return;
            }
            Navigator.pop(context, _controller.text);
          },
          child: const Text('Valider'),
        ),
      ],
    );
  }
}