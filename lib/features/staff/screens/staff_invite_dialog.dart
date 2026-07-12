/// Dialogue d'invitation d'un membre du staff.
///
/// Permet au vétérinaire d'inviter un nouveau membre (SELLER ou SUPERVISOR)
/// à rejoindre sa clinique. Retourne un [StaffInviteData] au caller
/// si l'invitation est confirmée, ou `null` si annulée.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/staff_model.dart';
import '../../../providers/staff_provider.dart';
import '../../../shared/feedback/snackbars.dart';

/// Dialogue modal d'invitation de staff.
class StaffInviteDialog extends StatefulWidget {
  const StaffInviteDialog({super.key});

  /// Affiche le dialogue et retourne les données d'invitation,
  /// ou `null` si annulé.
  static Future<StaffInviteData?> show(BuildContext context) {
    return showDialog<StaffInviteData>(
      context: context,
      builder: (context) => const StaffInviteDialog(),
    );
  }

  @override
  State<StaffInviteDialog> createState() => _StaffInviteDialogState();
}

class _StaffInviteDialogState extends State<StaffInviteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedRole = 'SELLER';
  bool _isSubmitting = false;

  /// Rôles disponibles pour le staff (SELLER et SUPERVISOR uniquement).
  static const List<Map<String, String>> _availableRoles = [
    {'value': 'SELLER', 'label': 'Vendeur', 'icon': '🛒'},
    {'value': 'SUPERVISOR', 'label': 'Superviseur', 'icon': '👔'},
  ];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Valide et soumet l'invitation.
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final provider = context.read<StaffProvider>();
    final data = StaffInviteData(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      role: _selectedRole,
    );

    final staff = await provider.inviteStaff(data);

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (staff != null) {
      AppSnackbars.success(
        context,
        '${staff.fullName} a été invité avec succès',
      );
      Navigator.of(context).pop(data);
    } else if (provider.actionFailure != null) {
      AppSnackbars.error(context, provider.actionFailure!.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.person_add,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inviter un membre',
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  'Ajouter un membre à votre équipe',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),

                // Sélection du rôle
                Text(
                  'Rôle *',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: _availableRoles
                      .map(
                        (role) => ButtonSegment(
                      value: role['value']!,
                      label: Text(role['label']!),
                      icon: Text(
                        role['icon']!,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  )
                      .toList(),
                  selected: {_selectedRole},
                  onSelectionChanged: (value) {
                    setState(() => _selectedRole = value.first);
                  },
                ),
                const SizedBox(height: 20),

                // Prénom
                TextFormField(
                  controller: _firstNameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Prénom *',
                    hintText: 'Marie',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Le prénom est requis';
                    }
                    if (value.trim().length < 2) {
                      return 'Minimum 2 caractères';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Nom
                TextFormField(
                  controller: _lastNameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nom *',
                    hintText: 'Dupont',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Le nom est requis';
                    }
                    if (value.trim().length < 2) {
                      return 'Minimum 2 caractères';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    hintText: 'marie.dupont@clinique.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'L\'email est requis';
                    }
                    final emailRegex = RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    );
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Format d\'email invalide';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Téléphone
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _handleSubmit(),
                  decoration: const InputDecoration(
                    labelText: 'Téléphone (optionnel)',
                    hintText: '+237 6XX XXX XXX',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),

                const SizedBox(height: 8),

                // Note informative
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Un email d\'invitation sera envoyé à cette adresse. '
                              'Le membre devra créer son mot de passe pour accéder '
                              'à la clinique.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton.icon(
          onPressed: _isSubmitting ? null : _handleSubmit,
          icon: _isSubmitting
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
              : const Icon(Icons.send),
          label: Text(_isSubmitting ? 'Envoi...' : 'Inviter'),
        ),
      ],
    );
  }
}