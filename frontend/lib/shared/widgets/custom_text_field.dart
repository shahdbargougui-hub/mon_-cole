import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

/// Champ de saisie personnalisé réutilisable conforme au design system Mon École.
/// Hauteur 52px, fond #F4F2FC, coins 14px, focus violet brandPrimary et gestion d'erreurs.
class CustomTextField extends StatefulWidget {
  /// Libellé d'en-tête ou de placeholder
  final String label;

  /// Contrôleur de texte
  final TextEditingController? controller;

  /// Indique s'il s'agit d'un champ mot de passe masqué
  final bool isPassword;

  /// Type de clavier
  final TextInputType keyboardType;

  /// Message d'erreur optionnel à afficher sous le champ
  final String? errorText;

  /// Icône affichée au début du champ
  final IconData? prefixIcon;

  /// Action lors de la modification de la valeur
  final ValueChanged<String>? onChanged;

  /// Crée une instance de [CustomTextField].
  const CustomTextField({
    super.key,
    required this.label,
    this.controller,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.errorText,
    this.prefixIcon,
    this.onChanged,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: widget.controller,
          obscureText: widget.isPassword ? _obscureText : false,
          keyboardType: widget.keyboardType,
          onChanged: widget.onChanged,
          style: AppTextStyles.bodyOf(context),
          decoration: InputDecoration(
            labelText: widget.label,
            fillColor: AppColors.getSurface(context),
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon, color: AppColors.getTextSecondary(context), size: 20)
                : null,
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : null,
          ),
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 14, color: AppColors.statusError),
                const SizedBox(width: 4),
                Text(
                  widget.errorText!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.statusError,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
