import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/validators.dart';
import 'package:vetcompagnon/providers/staff_provider.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';

class StaffInviteDialog extends StatefulWidget {
  const StaffInviteDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const StaffInviteDialog(),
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
  String _role = 'SELLER';
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<StaffProvider>();
    setState(() => _isLoading = true);
    final ok = await provider.inviteStaff(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      role: _role,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (ok) {
      AppSnackbars.success(context, 'Invitation envoyée');
      Navigator.of(context).pop();
    } else {
      AppSnackbars.error(context, "Échec de l'invitation");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Inviter un membre', style: AppTextStyles.titleLarge),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                label: 'Prénom',
                hint: 'Jean',
                controller: _firstNameController,
                validator: (v) =>
                    Validators.validateRequired(v, 'le prénom'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Nom',
                hint: 'Dupont',
                controller: _lastNameController,
                validator: (v) =>
                    Validators.validateRequired(v, 'le nom'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Email',
                hint: 'jean.dupont@clinique.fr',
                controller: _emailController,
                validator: Validators.validateEmail,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Téléphone (optionnel)',
                hint: '06 12 34 56 78',
                controller: _phoneController,
                validator: (_) => null,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Rôle', style: AppTextStyles.labelLarge),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'SELLER',
                    label: Text('Vendeur'),
                  ),
                  ButtonSegment(
                    value: 'SUPERVISOR',
                    label: Text('Superviseur'),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() => _role = s.first),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        AppButton(
          text: 'Inviter',
          onPressed: _isLoading ? null : _submit,
          isLoading: _isLoading,
        ),
      ],
    );
  }
}
