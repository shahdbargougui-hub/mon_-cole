import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/colors.dart';
import '../../shared/widgets/lottie_mascot.dart';
import '../../shared/widgets/lottie_feedback.dart';

/// Rôle : Écran de démonstration et galerie interactive pour valider le rendu visuel immédiat de toutes les animations Lottie (Mascotte 3D & Retours UI 2D).
/// Paramètres : [onBack] Callback optionnel pour la navigation de retour.
/// Retour : Un widget [Widget] sous forme de galerie de composants animés.
/// Cas d'erreur / Effets de bord : Aucun. Permet le basculement dynamique d'états d'animation.
class LottieShowcaseScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const LottieShowcaseScreen({super.key, this.onBack});

  @override
  State<LottieShowcaseScreen> createState() => _LottieShowcaseScreenState();
}

class _LottieShowcaseScreenState extends State<LottieShowcaseScreen> {
  MascotState _activeMascotState = MascotState.idle;
  FeedbackState _activeFeedbackState = FeedbackState.welcome;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Galerie Lottie 3D & 2D 🎭',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: const Color(0xFF1F1A3A),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1F1A3A)),
          onPressed: widget.onBack ?? () => Navigator.maybePop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE4DCF9), Color(0xFFF6F4FE)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Section 1 : Mascotte Robot 3D (LottieMascot) ──
                _buildMascotSection(),

                const SizedBox(height: 24),

                // ── Section 2 : Retours d'Expérience 2D (LottieFeedback) ──
                _buildFeedbackSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Rôle : Rendre la section de démonstration interactive de la mascotte 3D.
  /// Paramètres : Aucun.
  /// Retour : Un widget [Widget] contenant la mascotte active et les boutons de sélection d'état.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildMascotSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F6C5CE7),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C5CE7).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.smart_toy_rounded, color: Color(0xFF6C5CE7)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. Mascotte Robot IA 3D',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: const Color(0xFF1F1A3A),
                      ),
                    ),
                    Text(
                      'Composant <LottieMascot state="..." />',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Affichage central de la mascotte animée
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F5FE),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2DCF8)),
            ),
            child: Column(
              children: [
                LottieMascot(
                  state: _activeMascotState,
                  height: 170,
                  width: 170,
                ),
                const SizedBox(height: 8),
                Text(
                  'État Actif : ${_activeMascotState.name.toUpperCase()}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: const Color(0xFF6C5CE7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Puces de sélection d'état de la mascotte
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: MascotState.values.map((state) {
              final isSelected = state == _activeMascotState;
              return ChoiceChip(
                label: Text(state.name),
                selected: isSelected,
                selectedColor: const Color(0xFF6C5CE7),
                backgroundColor: const Color(0xFFF0ECFC),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF6C5CE7),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                onSelected: (val) {
                  if (val) setState(() => _activeMascotState = state);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Rôle : Rendre la section de démonstration des animations UI 2D (LottieFeedback).
  /// Paramètres : Aucun.
  /// Retour : Un widget [Widget] contenant le feedback 2D actif et les sélecteurs.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildFeedbackSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4E9BF5).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.touch_app_rounded, color: Color(0xFF4E9BF5)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2. Retours d\'Expérience UI 2D',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: const Color(0xFF1F1A3A),
                      ),
                    ),
                    Text(
                      'Composant <LottieFeedback state="..." />',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Affichage de l'animation 2D
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F8FE),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD6E6FE)),
            ),
            child: Column(
              children: [
                LottieFeedback(
                  state: _activeFeedbackState,
                  height: 140,
                  width: 140,
                ),
                const SizedBox(height: 8),
                Text(
                  'État Actif : ${_activeFeedbackState.name.toUpperCase()}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: const Color(0xFF4E9BF5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Puces de sélection d'état 2D
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: FeedbackState.values.map((state) {
              final isSelected = state == _activeFeedbackState;
              return ChoiceChip(
                label: Text(state.name),
                selected: isSelected,
                selectedColor: const Color(0xFF4E9BF5),
                backgroundColor: const Color(0xFFEBF3FE),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF4E9BF5),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                onSelected: (val) {
                  if (val) setState(() => _activeFeedbackState = state);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
