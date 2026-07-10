import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/user_model.dart';
import 'package:vetcompagnon/data/repositories/auth_repository.dart';
import 'package:vetcompagnon/providers/auth_provider.dart';
import 'package:vetcompagnon/services/auth_service.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = false;

  /// Resolves a possibly relative [photoUrl] to a fully qualified URL.
  /// Returns `null` when the user has no photo.
  String? _resolvePhotoUrl(String? photoUrl) {
    if (photoUrl == null || photoUrl.isEmpty) return null;
    if (photoUrl.startsWith('http')) return photoUrl;
    final path =
        photoUrl.startsWith('/') ? photoUrl.substring(1) : photoUrl;
    return '${AppConfig.r2BaseUrl}/$path';
  }

  String _initials(UserModel user) {
    final f = user.firstName.isNotEmpty ? user.firstName[0] : '';
    final l = user.lastName.isNotEmpty ? user.lastName[0] : '';
    final v = (f + l).toUpperCase();
    return v.isEmpty ? '?' : v;
  }

  String _roleLabel(String role) {
    switch (role.toUpperCase()) {
      case 'VET':
        return 'Vétérinaire';
      case 'SUPERVISOR':
        return 'Superviseur';
      case 'SELLER':
        return 'Vendeur';
      case 'SUPPLIER':
        return 'Fournisseur';
      case 'CLIENT':
        return 'Client';
      case 'SUPER_ADMIN':
        return 'Super Admin';
      default:
        return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon Profil')),
      body: user == null
          ? const Center(child: CircularProgressIndicator.adaptive())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(user),
                  const SizedBox(height: 16),
                  _buildInfoCard(user),
                  const SizedBox(height: 16),
                  _buildActionsCard(user),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(UserModel user) {
    final url = _resolvePhotoUrl(user.photoUrl);
    final initials = _initials(user);

    final Widget avatar = url == null
        ? CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primaryContainer,
            child: Text(
              initials,
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        : CachedNetworkImage(
            imageUrl: url,
            imageBuilder: (context, imageProvider) => CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primaryContainer,
              backgroundImage: imageProvider,
            ),
            placeholder: (context, _) => const SizedBox(
              width: 80,
              height: 80,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            errorWidget: (context, _, __) => CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primaryContainer,
              child: Text(
                initials,
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );

    return Card(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            avatar,
            const SizedBox(height: 12),
            Text(
              user.displayName,
              style: AppTextStyles.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                user.role.toUpperCase(),
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Info card ----------------
  Widget _buildInfoCard(UserModel user) {
    final isVet = user.role.toUpperCase() == 'VET';
    final hasPhone = user.phone != null && user.phone!.isNotEmpty;

    return Card(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.phone, color: AppColors.primary),
            title: Text(
              hasPhone ? user.phone! : 'Téléphone non renseigné',
              style: AppTextStyles.bodyLarge,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.badge, color: AppColors.primary),
            title: Text('Rôle : ${_roleLabel(user.role)}',
                style: AppTextStyles.bodyLarge),
          ),
          if (isVet && user.clinicId != null) ...[
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.local_hospital,
                  color: AppColors.primary),
              title: Text('Clinique : ${user.clinicId}',
                  style: AppTextStyles.bodyLarge),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------- Actions ----------------
  Widget _buildActionsCard(UserModel user) {
    final showPinSetup =
        !user.isPinSet && user.role.toUpperCase() != 'CLIENT';

    return Card(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          ListTile(
            leading:
                const Icon(Icons.edit_outlined, color: AppColors.primary),
            title: const Text('Modifier le profil'),
            trailing: const Icon(Icons.chevron_right,
                color: AppColors.textHint),
            onTap: () => _showEditProfileSheet(user),
          ),
          const Divider(height: 1),
          ListTile(
            leading:
                const Icon(Icons.lock_outline, color: AppColors.primary),
            title: const Text('Changer le mot de passe'),
            trailing: const Icon(Icons.chevron_right,
                color: AppColors.textHint),
            onTap: _showChangePasswordDialog,
          ),
          if (showPinSetup) ...[
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.password_outlined,
                  color: AppColors.primary),
              title: const Text('Configurer le code PIN'),
              trailing: const Icon(Icons.chevron_right,
                  color: AppColors.textHint),
              onTap: _showPinSetupDialog,
            ),
          ],
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: Text('Déconnexion',
                style: AppTextStyles.bodyLarge
                    .copyWith(color: AppColors.error)),
            onTap: _confirmLogout,
          ),
        ],
      ),
    );
  }

  // ---------------- Edit profile sheet ----------------
  void _showEditProfileSheet(UserModel user) {
    final firstNameCtrl = TextEditingController(text: user.firstName);
    final lastNameCtrl = TextEditingController(text: user.lastName);
    final phoneCtrl = TextEditingController(text: user.phone ?? '');
    final formKey = GlobalKey<FormState>();
    var saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Modifier le profil',
                        style: AppTextStyles.titleMedium,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Prénom',
                      controller: firstNameCtrl,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Champ requis'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Nom',
                      controller: lastNameCtrl,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Champ requis'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Téléphone',
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      text: 'Enregistrer',
                      isLoading: saving,
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        setSheetState(() => saving = true);
                        final result = await ctx
                            .read<AuthRepository>()
                            .updateProfile(
                              firstName: firstNameCtrl.text.trim(),
                              lastName: lastNameCtrl.text.trim(),
                              phone: phoneCtrl.text.trim().isEmpty
                                  ? null
                                  : phoneCtrl.text.trim(),
                            );
                        if (!ctx.mounted) return;
                        setSheetState(() => saving = false);
                        if (result is Success) {
                          await context.read<AuthProvider>().refreshUser();
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          AppSnackbars.success(
                              context, 'Profil mis à jour avec succès');
                        } else if (result is Failure) {
                          AppSnackbars.error(
                              context, (result as Failure).message);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ---------------- Change password dialog ----------------
  void _showChangePasswordDialog() {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var saving = false;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Changer le mot de passe'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextField(
                        label: 'Mot de passe actuel',
                        controller: oldCtrl,
                        obscureText: true,
                        validator: (v) =>
                            (v == null || v.isEmpty)
                                ? 'Champ requis'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: 'Nouveau mot de passe',
                        controller: newCtrl,
                        obscureText: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Champ requis';
                          if (v.length < 6) return 'Au moins 6 caractères';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: 'Confirmer le mot de passe',
                        controller: confirmCtrl,
                        obscureText: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Champ requis';
                          if (v != newCtrl.text) {
                            return 'Les mots de passe ne correspondent pas';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Annuler'),
                ),
                AppButton(
                  text: 'Modifier',
                  isLoading: saving,
                  fullWidth: false,
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    setDialogState(() => saving = true);
                    final result = await ctx.read<AuthService>().changePassword(
                      oldPassword: oldCtrl.text,
                      newPassword: newCtrl.text,
                      newPasswordConfirmation: confirmCtrl.text,
                    );
                    if (!ctx.mounted) return;
                    setDialogState(() => saving = false);
                    if (result is Success) {
                      Navigator.of(ctx).pop();
                      AppSnackbars.success(
                          context, 'Mot de passe modifié avec succès');
                    } else if (result is Failure) {
                      AppSnackbars.error(context, result.message);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ---------------- PIN setup dialog ----------------
  void _showPinSetupDialog() {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var saving = false;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Configurer le code PIN'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextField(
                        label: 'Code PIN (4 chiffres)',
                        controller: pinCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Champ requis';
                          if (v.length != 4) {
                            return 'Le code doit faire 4 chiffres';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: 'Confirmer le code PIN',
                        controller: confirmCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Champ requis';
                          if (v != pinCtrl.text) {
                            return 'Les codes ne correspondent pas';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Annuler'),
                ),
                AppButton(
                  text: 'Enregistrer',
                  isLoading: saving,
                  fullWidth: false,
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    setDialogState(() => saving = true);
                    final result = await ctx.read<AuthService>().setupPin(
                      pinCode: pinCtrl.text,
                      pinCodeConfirmation: confirmCtrl.text,
                    );
                    if (!ctx.mounted) return;
                    setDialogState(() => saving = false);
                    if (result is Success) {
                      await context.read<AuthProvider>().refreshUser();
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      AppSnackbars.success(
                          context, 'Code PIN configuré avec succès');
                    } else if (result is Failure) {
                      AppSnackbars.error(context, result.message);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ---------------- Logout ----------------
  Future<void> _confirmLogout() async {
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

    if (confirmed != true) return;

    setState(() => _loading = true);
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    setState(() => _loading = false);
    context.go('/login');
  }
}
