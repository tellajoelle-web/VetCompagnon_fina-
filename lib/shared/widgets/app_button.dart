/// Boutons réutilisables Material 3 de l'application.
///
/// Fournit plusieurs variantes :
/// - [AppButton.primary] : Bouton principal (CTA)
/// - [AppButton.outlined] : Bouton avec bordure
/// - [AppButton.text] : Bouton texte
/// - [AppButton.icon] : Bouton avec icône
/// - [AppButton.loading] : Bouton avec état de chargement
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Style de bouton.
enum AppButtonStyle { primary, outlined, text, danger }

/// Bouton réutilisable Material 3.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final bool isLoading;
  final bool isExpanded;
  final IconData? icon;
  final double? height;
  final EdgeInsets? padding;
  final TextStyle? textStyle;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = AppButtonStyle.primary,
    this.isLoading = false,
    this.isExpanded = false,
    this.icon,
    this.height,
    this.padding,
    this.textStyle,
  });

  /// Bouton principal (CTA).
  factory AppButton.primary({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    bool isExpanded = false,
    IconData? icon,
  }) {
    return AppButton(
      key: key,
      text: text,
      onPressed: onPressed,
      style: AppButtonStyle.primary,
      isLoading: isLoading,
      isExpanded: isExpanded,
      icon: icon,
    );
  }

  /// Bouton avec bordure.
  factory AppButton.outlined({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    bool isExpanded = false,
    IconData? icon,
  }) {
    return AppButton(
      key: key,
      text: text,
      onPressed: onPressed,
      style: AppButtonStyle.outlined,
      isLoading: isLoading,
      isExpanded: isExpanded,
      icon: icon,
    );
  }

  /// Bouton texte.
  factory AppButton.text({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
  }) {
    return AppButton(
      key: key,
      text: text,
      onPressed: onPressed,
      style: AppButtonStyle.text,
      isLoading: isLoading,
      icon: icon,
    );
  }

  /// Bouton danger (rouge).
  factory AppButton.danger({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    bool isExpanded = false,
    IconData? icon,
  }) {
    return AppButton(
      key: key,
      text: text,
      onPressed: onPressed,
      style: AppButtonStyle.danger,
      isLoading: isLoading,
      isExpanded: isExpanded,
      icon: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveOnPressed = isLoading ? null : onPressed;

    Widget button;

    switch (style) {
      case AppButtonStyle.primary:
        button = icon != null
            ? FilledButton.icon(
          onPressed: effectiveOnPressed,
          icon: Icon(icon),
          label: Text(text),
        )
            : FilledButton(
          onPressed: effectiveOnPressed,
          child: _buildContent(),
        );
        break;

      case AppButtonStyle.outlined:
        button = icon != null
            ? OutlinedButton.icon(
          onPressed: effectiveOnPressed,
          icon: Icon(icon),
          label: Text(text),
        )
            : OutlinedButton(
          onPressed: effectiveOnPressed,
          child: _buildContent(),
        );
        break;

      case AppButtonStyle.text:
        button = icon != null
            ? TextButton.icon(
          onPressed: effectiveOnPressed,
          icon: Icon(icon),
          label: Text(text),
        )
            : TextButton(
          onPressed: effectiveOnPressed,
          child: _buildContent(),
        );
        break;

      case AppButtonStyle.danger:
        button = icon != null
            ? FilledButton.icon(
          onPressed: effectiveOnPressed,
          icon: Icon(icon),
          label: Text(text),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
        )
            : FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
          child: _buildContent(),
        );
        break;
    }

    if (isExpanded) {
      button = SizedBox(width: double.infinity, child: button);
    }

    if (height != null) {
      button = SizedBox(height: height, child: button);
    }

    return button;
  }

  Widget _buildContent() {
    if (isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      );
    }
    return Text(text, style: textStyle);
  }
}

/// Bouton icône Material 3.
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final double size;
  final bool isLoading;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color,
    this.size = 24,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        width: size + 16,
        height: size + 16,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: size, color: color),
      tooltip: tooltip,
    );
  }
}