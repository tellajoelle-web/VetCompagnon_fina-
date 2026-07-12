/// Champ de texte réutilisable avec validation Material 3.
///
/// Fonctionnalités :
/// - Validation intégrée
/// - Icône de préfixe/suffixe
/// - Bouton de visibilité pour mot de passe
/// - États : normal, erreur, désactivé
/// - Labels et hints personnalisables
library;

import 'package:flutter/material.dart';

/// Champ de texte réutilisable.
class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconTap;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final bool required;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;
  final EdgeInsets? contentPadding;
  final Widget? suffix;

  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconTap,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.required = false,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.focusNode,
    this.contentPadding,
    this.suffix,
  });

  /// Champ email.
  static AppTextField email({
    Key? key,
    TextEditingController? controller,
    String? label,
    String? hint,
    FormFieldValidator<String>? validator,
  }) {
    return AppTextField(
      key: key,
      controller: controller,
      label: label ?? 'Email',
      hint: hint ?? 'exemple@email.com',
      prefixIcon: Icons.email_outlined,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      required: true,
      validator: validator ??
              (value) {
            if (value == null || value.isEmpty) {
              return 'L\'email est requis';
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Format d\'email invalide';
            }
            return null;
          },
    );
  }

  /// Champ mot de passe avec toggle de visibilité.
  ///
  /// ✅ Retourne un Widget (pas un AppTextField) car il utilise
  /// un StatefulWidget interne pour gérer le toggle.
  static Widget password({
    Key? key,
    TextEditingController? controller,
    String? label,
    String? hint,
    FormFieldValidator<String>? validator,
  }) {
    return _AppPasswordField(
      key: key,
      controller: controller,
      label: label,
      hint: hint,
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                children: [
                  TextSpan(text: label),
                  if (required)
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                ],
              ),
            ),
          ),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          readOnly: readOnly,
          enabled: enabled,
          maxLines: obscureText ? 1 : maxLines,
          maxLength: maxLength,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          focusNode: focusNode,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          validator: validator,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            errorText: errorText,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
            suffixIcon: suffix ??
                (suffixIcon != null
                    ? GestureDetector(
                  onTap: onSuffixIconTap,
                  child: Icon(suffixIcon),
                )
                    : null),
            contentPadding:
            contentPadding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}

/// Champ mot de passe avec toggle de visibilité (StatefulWidget).
class _AppPasswordField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final FormFieldValidator<String>? validator;

  const _AppPasswordField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.validator,
  });

  @override
  State<_AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<_AppPasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      label: widget.label ?? 'Mot de passe',
      hint: widget.hint ?? '••••••••',
      prefixIcon: Icons.lock_outline,
      obscureText: _obscureText,
      textInputAction: TextInputAction.done,
      required: true,
      validator: widget.validator ??
              (value) {
            if (value == null || value.isEmpty) {
              return 'Le mot de passe est requis';
            }
            if (value.length < 6) {
              return 'Minimum 6 caractères';
            }
            return null;
          },
      suffix: IconButton(
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        ),
        onPressed: () => setState(() => _obscureText = !_obscureText),
      ),
    );
  }
}