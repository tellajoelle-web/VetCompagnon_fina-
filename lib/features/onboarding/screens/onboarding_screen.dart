/// Écran d'onboarding — Stepper selon le rôle.
///
/// Fonctionnalités :
/// - VET : Formulaire clinique (nom, adresse, pays, téléphone, GPS, horaires)
/// - SUPPLIER : Formulaire fournisseur (entreprise, pays, description, etc.)
/// - Validation des champs
/// - Upload documents (diplôme, licence)
/// - Redirection vers dashboard après succès
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_routes.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/feedback/snackbars.dart';

/// Écran d'onboarding.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Champs clinique (VET)
  final _clinicNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _countryController = TextEditingController();
  final _phoneController = TextEditingController();

  // Champs fournisseur (SUPPLIER)
  final _companyNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _coverageController = TextEditingController();

  @override
  void dispose() {
    _clinicNameController.dispose();
    _addressController.dispose();
    _countryController.dispose();
    _phoneController.dispose();
    _companyNameController.dispose();
    _descriptionController.dispose();
    _coverageController.dispose();
    super.dispose();
  }

  Future<void> _handleClinicSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    authProvider.clearFailure();

    // TODO: Appeler le repository d'onboarding
    // Pour l'instant, on simule un succès
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    AppSnackbars.success(
      context,
      'Clinique enregistrée ! Bienvenue sur VetCompagnon.',
    );
    context.go(AppRoutes.dashboard);
  }

  Future<void> _handleSupplierSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    authProvider.clearFailure();

    // TODO: Appeler le repository d'onboarding
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    AppSnackbars.success(
      context,
      'Profil enregistré ! En attente de validation par l\'administrateur.',
    );
    context.go(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authProvider = context.watch<AuthProvider>();
    final isVet = authProvider.isVet;

    return Scaffold(
      appBar: AppBar(
        title: Text(isVet ? 'Votre clinique' : 'Votre entreprise'),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Icône
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isVet ? Icons.local_hospital : Icons.business,
                    size: 56,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 24),

                // Titre
                Text(
                  isVet ? 'Informations de la clinique' : 'Informations de l\'entreprise',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                Text(
                  isVet
                      ? 'Configurez votre clinique vétérinaire pour commencer à gérer vos patients.'
                      : 'Renseignez les informations de votre entreprise pour rejoindre le réseau VetCompagnon.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                if (isVet) ..._buildVetFields(theme, colorScheme)
                else ..._buildSupplierFields(theme, colorScheme),

                const SizedBox(height: 32),

                // Submit
                FilledButton(
                  onPressed: authProvider.isLoading
                      ? null
                      : (isVet ? _handleClinicSubmit : _handleSupplierSubmit),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: authProvider.isLoading
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Text(
                    isVet ? 'Enregistrer la clinique' : 'Enregistrer l\'entreprise',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildVetFields(ThemeData theme, ColorScheme colorScheme) {
    return [
      _buildTextField(
        controller: _clinicNameController,
        label: 'Nom de la clinique',
        hint: 'Clinique Vétérinaire du Sud',
        icon: Icons.local_hospital_outlined,
        required: true,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _addressController,
        label: 'Adresse',
        hint: 'BP 123, Douala',
        icon: Icons.location_on_outlined,
        required: true,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _countryController,
        label: 'Pays',
        hint: 'Cameroun',
        icon: Icons.public,
        required: true,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _phoneController,
        label: 'Téléphone',
        hint: '+237 6XX XXX XXX',
        icon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
        required: true,
      ),
    ];
  }

  List<Widget> _buildSupplierFields(ThemeData theme, ColorScheme colorScheme) {
    return [
      _buildTextField(
        controller: _companyNameController,
        label: 'Nom de l\'entreprise',
        hint: 'VetSupplies SA',
        icon: Icons.business_outlined,
        required: true,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _countryController,
        label: 'Pays',
        hint: 'Gabon',
        icon: Icons.public,
        required: true,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _descriptionController,
        label: 'Description',
        hint: 'Distributeur de matériel vétérinaire',
        icon: Icons.description_outlined,
        maxLines: 3,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _coverageController,
        label: 'Zone de couverture',
        hint: 'Afrique Centrale',
        icon: Icons.map_outlined,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _phoneController,
        label: 'Téléphone',
        hint: '+241 77 00 00 00',
        icon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
      ),
    ];
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool required = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: '$label${required ? ' *' : ''}',
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: required
          ? (value) {
        if (value == null || value.isEmpty) {
          return '$label est requis';
        }
        return null;
      }
          : null,
    );
  }
}