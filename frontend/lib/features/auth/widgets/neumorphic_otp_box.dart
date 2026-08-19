import 'package:flutter/material.dart';

/// Rôle : Bloc de saisie unitaire avec ombre Neumorphique douce, animation d'échelle, curseur clignotant et lueur de statut.
/// Paramètres :
///   - [digit] : Le chiffre actuellement saisi dans cette case (ou vide).
///   - [isFocused] : Si vrai, la case est active et affiche le curseur clignotant.
///   - [isSuccess] : Si vrai, affiche une lueur verte de validation.
///   - [isError] : Si vrai, affiche une lueur rouge d'erreur.
///   - [scale] : Facteur d'échelle d'animation de frappe (par défaut 1.0).
///   - [onTap] : Action déclenchée au tap manuel sur la case.
/// Retour : Un widget [Widget] sous forme de bloc Neumorphique tactile.
/// Cas d'erreur / Effets de bord : Gère l'animation locale du curseur clignotant sans effet secondaire global.
class NeumorphicOtpBox extends StatefulWidget {
  final String digit;
  final bool isFocused;
  final bool isSuccess;
  final bool isError;
  final double scale;
  final VoidCallback? onTap;

  const NeumorphicOtpBox({
    super.key,
    required this.digit,
    required this.isFocused,
    this.isSuccess = false,
    this.isError = false,
    this.scale = 1.0,
    this.onTap,
  });

  @override
  State<NeumorphicOtpBox> createState() => _NeumorphicOtpBoxState();
}

class _NeumorphicOtpBoxState extends State<NeumorphicOtpBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cursorController;
  late final Animation<double> _cursorOpacity;

  @override
  void initState() {
    super.initState();
    // Animation du curseur clignotant doux |
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..repeat(reverse: true);

    _cursorOpacity = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _cursorController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Détermination des couleurs de bordure et d'ombre selon l'état (Succès / Erreur / Focus / Neutre)
    Color borderColor;
    List<BoxShadow> shadows;

    if (widget.isSuccess) {
      borderColor = const Color(0xFF2ECC71); // Vert lueur succès
      shadows = [
        BoxShadow(
          color: const Color(0xFF2ECC71).withOpacity(0.35),
          blurRadius: 14,
          spreadRadius: 1,
          offset: const Offset(0, 4),
        ),
        const BoxShadow(
          color: Colors.white,
          blurRadius: 6,
          offset: Offset(-3, -3),
        ),
      ];
    } else if (widget.isError) {
      borderColor = const Color(0xFFFF5A6E); // Rouge lueur erreur
      shadows = [
        BoxShadow(
          color: const Color(0xFFFF5A6E).withOpacity(0.4),
          blurRadius: 14,
          spreadRadius: 1,
          offset: const Offset(0, 4),
        ),
        const BoxShadow(
          color: Colors.white,
          blurRadius: 6,
          offset: Offset(-3, -3),
        ),
      ];
    } else if (widget.isFocused) {
      borderColor = const Color(0xFF6C5CE7); // Violet marque actif
      shadows = [
        BoxShadow(
          color: const Color(0xFF6C5CE7).withOpacity(0.25),
          blurRadius: 12,
          spreadRadius: 1,
          offset: const Offset(0, 4),
        ),
        const BoxShadow(
          color: Colors.white,
          blurRadius: 6,
          offset: Offset(-3, -3),
        ),
      ];
    } else {
      borderColor = Colors.white;
      // Ombre Neumorphique standard (Lumière haut-gauche, ombre portée bas-droite)
      shadows = const [
        BoxShadow(
          color: Colors.white,
          blurRadius: 8,
          offset: Offset(-4, -4),
        ),
        BoxShadow(
          color: Color(0x1F5A46B4),
          blurRadius: 12,
          offset: Offset(4, 6),
        ),
      ];
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: widget.scale,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 62,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F5FE),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: widget.isFocused || widget.isSuccess || widget.isError ? 2.5 : 1.5,
            ),
            boxShadow: shadows,
          ),
          child: Center(
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  /// Rôle : Générer le contenu textuel interne (chiffre entré, curseur clignotant ou point résiduel).
  /// Paramètres : Aucun.
  /// Retour : Un widget [Widget] contenant le chiffre ou le curseur.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildContent() {
    if (widget.digit.isNotEmpty) {
      // Chiffre entré avec animation fondu
      return AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: 1.0,
        child: Text(
          widget.digit,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F1A3A),
            fontFamily: 'Roboto',
          ),
        ),
      );
    }

    if (widget.isFocused) {
      // Curseur clignotant doux en champ actif
      return FadeTransition(
        opacity: _cursorOpacity,
        child: Container(
          width: 2.5,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xFF6C5CE7),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
    }

    // Point d'emplacement discret pour champ non renseigné et non actif
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: Color(0xFFC0BACD),
        shape: BoxShape.circle,
      ),
    );
  }
}
