import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';

import 'package:vetcompagnon/providers/auth_provider.dart';
import 'package:vetcompagnon/data/repositories/onboarding_repository.dart';
import 'package:vetcompagnon/data/models/clinic_onboarding_model.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Vet clinic form
  final _vetFormKey = GlobalKey<FormState>();
  final _clinicNameCtrl = TextEditingController();
  final _clinicAddressCtrl = TextEditingController();
  final _clinicCountryCtrl = TextEditingController(text: 'Cameroun');
  final _clinicPhoneCtrl = TextEditingController();
  final _clinicHoursCtrl = TextEditingController();

  // Supplier form
  final _supplierFormKey = GlobalKey<FormState>();
  final _companyNameCtrl = TextEditingController();
  final _supplierCountryCtrl = TextEditingController(text: 'Cameroun');
  final _supplierDescriptionCtrl = TextEditingController();
  final _supplierAddressCtrl = TextEditingController();
  final _supplierCoverageCtrl = TextEditingController();
  final _supplierPhoneCtrl = TextEditingController();

  // Document uploads (vet)
  String? _diplomaPath;
  String? _licensePath;

  bool _submitting = false;

  @override
  void dispose() {
    _clinicNameCtrl.dispose();
    _clinicAddressCtrl.dispose();
    _clinicCountryCtrl.dispose();
    _clinicPhoneCtrl.dispose();
    _clinicHoursCtrl.dispose();
    _companyNameCtrl.dispose();
    _supplierCountryCtrl.dispose();
    _supplierDescriptionCtrl.dispose();
    _supplierAddressCtrl.dispose();
    _supplierCoverageCtrl.dispose();
    _supplierPhoneCtrl.dispose();
    super.dispose();
  }

  bool _getIsVet(AuthProvider auth) {
    final user = auth.user;
    if (user == null) return true;
    return user.isVet;
  }

  Future<void> _pickDocument(String type, void Function(String) onPicked) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );
      if (result != null && result.files.single.path != null) {
        onPicked(result.files.single.path!);
      }
    } catch (_) {
      if (mounted) {
        AppSnackbars.error(context, 'Impossible de sélectionner le fichier.');
      }
    }
  }

  // ---------------- Submit: VET ----------------
  Future<void> _submitVet() async {
    if (!_vetFormKey.currentState!.validate()) return;

    final diplomaPath = _diplomaPath;
    final licensePath = _licensePath;

    setState(() => _submitting = true);
    try {
      final repo = context.read<OnboardingRepository>();
      final auth = context.read<AuthProvider>();

      final request = ClinicOnboardingRequest(
        clinicName: _clinicNameCtrl.text.trim(),
        address: _clinicAddressCtrl.text.trim(),
        country: _clinicCountryCtrl.text.trim(),
        phone: _clinicPhoneCtrl.text.trim().isEmpty
            ? null
            : _clinicPhoneCtrl.text.trim(),
        openingHours: _clinicHoursCtrl.text.trim().isEmpty
            ? null
            : [_clinicHoursCtrl.text.trim()],
      );

      final result = await repo.onboardClinic(request);
      if (result is Failure) {
        if (mounted) {
          AppSnackbars.error(context, (result as Failure).message);
        }
        setState(() => _submitting = false);
        return;
      }

      // Upload documents.
      if (diplomaPath != null) {
        await repo.uploadDocument(
          type: 'DIPLOMA',
          filePath: diplomaPath,
        );
      }
      if (licensePath != null) {
        await repo.uploadDocument(
          type: 'PROFESSIONAL_LICENSE',
          filePath: licensePath,
        );
      }

      auth.completeOnboarding();

      if (mounted) {
        AppSnackbars.success(context, 'Inscription finalisée avec succès');
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        AppSnackbars.error(
          context,
          'Une erreur est survenue. Veuillez réessayer.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  // ---------------- Submit: SUPPLIER ----------------
  Future<void> _submitSupplier() async {
    if (!_supplierFormKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final repo = context.read<OnboardingRepository>();
      final auth = context.read<AuthProvider>();

      final request = SupplierOnboardingRequest(
        companyName: _companyNameCtrl.text.trim(),
        country: _supplierCountryCtrl.text.trim(),
        description: _supplierDescriptionCtrl.text.trim().isEmpty
            ? null
            : _supplierDescriptionCtrl.text.trim(),
        address: _supplierAddressCtrl.text.trim().isEmpty
            ? null
            : _supplierAddressCtrl.text.trim(),
        coverageRegion: _supplierCoverageCtrl.text.trim().isEmpty
            ? null
            : _supplierCoverageCtrl.text.trim(),
        phone: _supplierPhoneCtrl.text.trim().isEmpty
            ? null
            : _supplierPhoneCtrl.text.trim(),
      );

      final result = await repo.onboardSupplier(request);
      if (result is Failure) {
        if (mounted) {
          AppSnackbars.error(context, (result as Failure).message);
        }
        setState(() => _submitting = false);
        return;
      }

      auth.completeOnboarding();

      if (mounted) {
        AppSnackbars.success(context, 'Inscription finalisée avec succès');
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        AppSnackbars.error(
          context,
          'Une erreur est survenue. Veuillez réessayer.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isVet = _getIsVet(auth);

    return Scaffold(
      appBar: AppBar(
        title: Text(isVet ? 'Finaliser l\'inscription' : 'Finaliser l\'inscription'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: _submitting
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator.adaptive(),
                    SizedBox(height: 16),
                    Text('Traitement en cours...'),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Logo(),
                    const SizedBox(height: 8),
                    Text(
                      isVet
                          ? 'Configurez votre clinique vétérinaire'
                          : 'Configurez votre compte fournisseur',
                      style: AppTextStyles.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isVet
                          ? 'Renseignez les informations de votre clinique pour terminer votre inscription.'
                          : 'Renseignez les informations de votre entreprise pour terminer votre inscription.',
                      style: AppTextStyles.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (isVet) _buildVetForm() else _buildSupplierForm(),
                  ],
                ),
              ),
      ),
    );
  }

  // ---------------- VET FORM ----------------
  Widget _buildVetForm() {
    return Form(
      key: _vetFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Nom de la clinique *',
            hint: 'Ex: Clinique Vétérinaire Centrale',
            controller: _clinicNameCtrl,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Adresse *',
            hint: 'Ex: Rue du Marché, Yaoundé',
            controller: _clinicAddressCtrl,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Pays *',
            controller: _clinicCountryCtrl,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Téléphone',
            hint: '+237 ...',
            controller: _clinicPhoneCtrl,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Heures d\'ouverture (optionnel)',
            hint: 'Ex: Lun-Ven 8h-18h, Sam 9h-13h',
            controller: _clinicHoursCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: 20),
          Text(
            'DOCUMENTS',
            style: AppTextStyles.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _DocumentPickerTile(
            title: 'Diplôme',
            icon: Icons.school_outlined,
            path: _diplomaPath,
            onTap: () => _pickDocument('DIPLOMA', (p) {
              setState(() => _diplomaPath = p);
            }),
            onClear: _diplomaPath == null
                ? null
                : () => setState(() => _diplomaPath = null),
          ),
          const SizedBox(height: 8),
          _DocumentPickerTile(
            title: 'Licence professionnelle',
            icon: Icons.badge_outlined,
            path: _licensePath,
            onTap: () => _pickDocument('PROFESSIONAL_LICENSE', (p) {
              setState(() => _licensePath = p);
            }),
            onClear: _licensePath == null
                ? null
                : () => setState(() => _licensePath = null),
          ),
          const SizedBox(height: 24),
          AppButton(
            text: 'Finaliser l\'inscription',
            isLoading: _submitting,
            onPressed: _submitVet,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ---------------- SUPPLIER FORM ----------------
  Widget _buildSupplierForm() {
    return Form(
      key: _supplierFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Nom de l\'entreprise *',
            hint: 'Ex: AgriSupply SARL',
            controller: _companyNameCtrl,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Pays *',
            controller: _supplierCountryCtrl,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Description',
            hint: 'Décrivez votre activité',
            controller: _supplierDescriptionCtrl,
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Adresse',
            controller: _supplierAddressCtrl,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Région de couverture',
            hint: 'Ex: Centre, Littoral',
            controller: _supplierCoverageCtrl,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Téléphone',
            hint: '+237 ...',
            controller: _supplierPhoneCtrl,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 24),
          AppButton(
            text: 'Finaliser l\'inscription',
            isLoading: _submitting,
            onPressed: _submitSupplier,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------------- Helper widgets ----------------
class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(
          Icons.pets,
          size: 44,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _DocumentPickerTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? path;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _DocumentPickerTile({
    required this.title,
    required this.icon,
    required this.path,
    required this.onTap,
    this.onClear,
  });

  String _fileName(String p) {
    final file = File(p);
    return file.path.split(Platform.pathSeparator).last;
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = path != null;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: hasFile
              ? AppColors.success.withValues(alpha: 0.5)
              : AppColors.outlineVariant,
        ),
      ),
      child: ListTile(
        leading: Icon(
          hasFile ? Icons.check_circle : icon,
          color: hasFile ? AppColors.success : AppColors.primary,
        ),
        title: Text(title),
        subtitle: Text(
          hasFile ? _fileName(path!) : 'Aucun fichier sélectionné',
          style: TextStyle(
            color: hasFile ? AppColors.success : AppColors.textHint,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: hasFile && onClear != null
            ? IconButton(
                icon: const Icon(Icons.close, color: AppColors.textHint),
                onPressed: onClear,
              )
            : const Icon(Icons.attach_file, color: AppColors.textHint),
        onTap: onTap,
      ),
    );
  }
}
