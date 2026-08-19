import 'dart:async';
import 'package:flutter/material.dart';

import 'widgets/ios_device_frame.dart';
import 'widgets/neumorphic_otp_box.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Rôle : Écran principal de Vérification OTP avec maquette iOS, design Neumorphique, animations haute fidélité et gestion du routage.
/// Paramètres : 
///   - [destination] : Numéro ou e-mail auquel le code a été transmis.
///   - [onVerified] : Callback déclenché suite à la vérification réussie du code OTP.
///   - [onBack] : Callback de retour vers l'écran précédent.
/// Retour : Un widget [Widget] sous forme d'écran complet réactif.
/// Cas d'erreur / Effets de bord : Gère la secousse horizontale et la lueur rouge sur code erroné, et déclenche le compte à rebours dynamique.
class OtpVerificationScreen extends StatefulWidget {
  final String destination;
  final VoidCallback onVerified;
  final VoidCallback onBack;

  const OtpVerificationScreen({
    super.key,
    this.destination = "+216 98 123 456",
    required this.onVerified,
    required this.onBack,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with TickerProviderStateMixin {
  // ── Saisie des 4 chiffres (État initial : 0, 2, 4, [vide]) ────────────────
  final List<String> _digits = ['0', '2', '4', ''];
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  int _activeFocusIndex = 3; // Le 4ème bloc est actif par défaut

  // ── Contrôleurs d'échelle d'animation par bloc ──────────────────────────────
  final List<double> _boxScales = List.generate(4, (_) => 1.0);

  // ── Animation de secousse d'erreur (Shake Animation) ──────────────────────
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  // ── Animation du bouton "Renvoyer" ─────────────────────────────────────────
  late final AnimationController _buttonBounceController;
  late final Animation<double> _buttonBounceScale;



  // ── Compte à Rebours (20 secondes) ─────────────────────────────────────────
  int _secondsRemaining = 20;
  Timer? _timer;

  // ── États d'affichage ──────────────────────────────────────────────────────
  bool _isSuccess = false;
  bool _isError = false;
  String? _toastMessage;
  bool _isToastSuccess = true;
  bool _useMockupFrame = true; // Affichage dans la maquette iOS

  @override
  void initState() {
    super.initState();
    _startCountdownTimer();

    // Configuration de la secousse horizontale en cas d'erreur
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -14.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -14.0, end: 14.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 14.0, end: -10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.easeInOut,
    ));

    // Configuration du rebond pour le bouton "Renvoyer"
    _buttonBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.94,
      upperBound: 1.0,
    )..value = 1.0;

    _buttonBounceScale = CurvedAnimation(
      parent: _buttonBounceController,
      curve: Curves.easeOutCubic,
    );



    // Focus initial sur le 4ème champ vide
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focusNodes[3].canRequestFocus) {
        _focusNodes[3].requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    _buttonBounceController.dispose();
    for (var fn in _focusNodes) {
      fn.dispose();
    }
    super.dispose();
  }

  /// Rôle : Démarrer ou réinitialiser le compte à rebours dynamique de 20 secondes.
  /// Paramètres : Aucun.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Met à jour le temps restant chaque seconde via [setState].
  void _startCountdownTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 20);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  /// Rôle : Formater le nombre de secondes restantes au format standard "0:00:SS".
  /// Paramètres : Aucun.
  /// Retour : Une chaîne de caractères [String] formatée.
  /// Cas d'erreur / Effets de bord : Aucun.
  String _formatTimerText() {
    final seconds = _secondsRemaining.toString().padLeft(2, '0');
    return '0:00:$seconds';
  }

  /// Rôle : Obtenir la couleur dynamique du texte de compte à rebours selon le temps restant.
  /// Paramètres : Aucun.
  /// Retour : Une couleur [Color] (Bleu >10s, Ambre <=10s, Rouge <=5s).
  /// Cas d'erreur / Effets de bord : Aucun.
  Color _getTimerColor() {
    if (_secondsRemaining > 10) {
      return const Color(0xFF4A67FF); // Bleu dynamique
    } else if (_secondsRemaining > 5) {
      return const Color(0xFFFF9F43); // Ambre chaud
    } else {
      return const Color(0xFFFF3B30); // Rouge alerte
    }
  }

  /// Rôle : Simuler une pulsation d'échelle sur une case spécifique lors de la saisie d'un chiffre.
  /// Paramètres : [index] Indice du bloc (0 à 3).
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Anime brièvement [_boxScales[index]].
  void _triggerBoxPulse(int index) {
    setState(() => _boxScales[index] = 1.18);
    Future.delayed(const Duration(milliseconds: 140), () {
      if (mounted) {
        setState(() => _boxScales[index] = 1.0);
      }
    });
  }

  /// Rôle : Traiter l'entrée d'un chiffre dans un bloc OTP et vérifier automatiquement la totalité du code.
  /// Paramètres : 
  ///   - [index] Indice du bloc modifié.
  ///   - [value] Caractère saisi.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Déclenche la vérification dès que les 4 chiffres sont saisis.
  void _onDigitEntered(int index, String value) {
    if (value.isEmpty) return;

    final char = value.substring(value.length - 1);
    _triggerBoxPulse(index);

    setState(() {
      _digits[index] = char;
      _isError = false;
      _toastMessage = null;
    });

    if (index < 3) {
      setState(() => _activeFocusIndex = index + 1);
      _focusNodes[index + 1].requestFocus();
    } else {
      // 4ème chiffre saisi : lancer la vérification du code complet
      _evaluateOtpCode();
    }
  }

  /// Rôle : Gérer la touche d'effacement (backspace) pour revenir au champ précédent.
  /// Paramètres : [index] Indice du bloc actuellement sélectionné.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Efface le chiffre et déplace le focus vers la gauche.
  void _onBackspacePressed(int index) {
    setState(() {
      _digits[index] = '';
      _isError = false;
      if (index > 0) {
        _activeFocusIndex = index - 1;
        _focusNodes[index - 1].requestFocus();
      }
    });
  }

  /// Rôle : Évaluer le code OTP saisi (0246 est le code valide de démonstration).
  /// Paramètres : Aucun.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Déclenche l'animation de succès et le routage, ou l'animation de secousse d'erreur.
  void _evaluateOtpCode() {
    final fullCode = _digits.join();
    if (fullCode == '0246') {
      _triggerSuccessFlow();
    } else {
      _triggerErrorFlow();
    }
  }

  /// Rôle : Exécuter l'animation de validation réussie avec lueur verte, icône checkmark et redirection automatique.
  /// Paramètres : Aucun.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Active [_isSuccess], affiche le toast, puis appelle [widget.onVerified].
  void _triggerSuccessFlow() {
    setState(() {
      _isSuccess = true;
      _isError = false;
      _toastMessage = "✓ Code 0246 vérifié avec succès !";
      _isToastSuccess = true;
    });

    // Redirection automatique après 1.5 secondes
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        widget.onVerified();
      }
    });
  }

  /// Rôle : Exécuter l'animation d'erreur avec secousse horizontale, lueur rouge et réinitialisation du curseur.
  /// Paramètres : Aucun.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Déclenche l'animation shake et réinitialise la saisie après échec.
  void _triggerErrorFlow() {
    setState(() {
      _isError = true;
      _isSuccess = false;
      _toastMessage = "✕ Code incorrect. Essayez le code 0246.";
      _isToastSuccess = false;
    });

    _shakeController.reset();
    _shakeController.forward();

    // Réinitialiser vers le premier champ après l'effet d'erreur
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted && _isError) {
        setState(() {
          _digits[0] = '';
          _digits[1] = '';
          _digits[2] = '';
          _digits[3] = '';
          _activeFocusIndex = 0;
          _isError = false;
        });
        _focusNodes[0].requestFocus();
      }
    });
  }

  /// Rôle : Gérer l'action sur le bouton "Renvoyer" (rebond d'échelle, lueur et réinitialisation du chrono).
  /// Paramètres : Aucun.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Réinitialise le chrono à 20s et réinitialise l'état vers (0, 2, 4, [vide]).
  void _handleResendAction() {
    _buttonBounceController.reverse().then((_) {
      _buttonBounceController.forward();
    });

    _startCountdownTimer();

    setState(() {
      _digits[0] = '0';
      _digits[1] = '2';
      _digits[2] = '4';
      _digits[3] = '';
      _activeFocusIndex = 3;
      _isSuccess = false;
      _isError = false;
      _toastMessage = "📱 Nouveau SMS envoyé ! Code de démonstration : 0246";
      _isToastSuccess = true;
    });

    _focusNodes[3].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    // Rendement de l'écran principal enveloppé dans la maquette iOS
    return Scaffold(
      backgroundColor: const Color(0xFFE2DCF8),
      body: SafeArea(
        child: Column(
          children: [
            // ── Barre Supérieure de Contrôle Rapide et Routage ──
            _buildDemoControlHeader(),

            // ── Contenu principal (Écran OTP dans la Maquette iOS) ──
            Expanded(
              child: IosDeviceFrame(
                showFrame: _useMockupFrame,
                child: _buildOtpContentInsideFrame(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Rôle : Construire le panneau supérieur permettant de tester les scénarios (Succès, Erreur, Bascule Maquette).
  /// Paramètres : Aucun.
  /// Retour : Un widget [Widget] pour la barre d'outils de démonstration.
  /// Cas d'erreur / Effets de bord : Modifie l'état de l'application pour les tests instantanés.
  Widget _buildDemoControlHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white.withOpacity(0.85),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2ECC71),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
              onPressed: () {
                setState(() {
                  _digits[0] = '0';
                  _digits[1] = '2';
                  _digits[2] = '4';
                  _digits[3] = '6';
                });
                _evaluateOtpCode();
              },
              icon: const Icon(Icons.check_circle, size: 16),
              label: const Text('Tester Succès (0246)', style: TextStyle(fontSize: 12)),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5A6E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
              onPressed: () {
                setState(() {
                  _digits[0] = '0';
                  _digits[1] = '9';
                  _digits[2] = '9';
                  _digits[3] = '9';
                });
                _evaluateOtpCode();
              },
              icon: const Icon(Icons.cancel, size: 16),
              label: const Text('Tester Erreur (0999)', style: TextStyle(fontSize: 12)),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
              onPressed: () => setState(() => _useMockupFrame = !_useMockupFrame),
              icon: Icon(
                _useMockupFrame ? Icons.phone_iphone : Icons.fullscreen,
                size: 16,
              ),
              label: Text(
                _useMockupFrame ? 'Mode Plein Écran' : 'Mode Maquette iOS',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Rôle : Rendre la structure interne de l'écran OTP conformément à image_5.png.
  /// Paramètres : Aucun.
  /// Retour : Un widget [Widget] contenant le titre, le sous-titre, les 4 cases Neumorphiques, le chrono et le bouton Renvoyer.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildOtpContentInsideFrame() {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1F1A3A), size: 20),
          onPressed: widget.onBack,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Animation Lottie d'envoi OTP 📩 ──
              const Center(
                child: AppNetworkLottie(
                  url: AppLottieRegistry.otpSendingLoop,
                  width: 160,
                  height: 160,
                  fallbackIcon: Icons.mark_email_read_rounded,
                ),
              ),
              const SizedBox(height: 8),

              // ── Titre Principal Verbatim image_5.png ──
              const Text(
                'Vérification OTP',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F1A3A),
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              // ── Sous-titre Lisible (Correction de l'image_5.png) ──
              const Text(
                'Entrez le code à 4 chiffres reçu par SMS.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6E6A8A),
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),

              // ── Ligne unique de 4 Blocs OTP Neumorphiques avec Secousse Shake ──
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(_shakeAnimation.value, 0),
                    child: child,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(4, (index) {
                    return SizedBox(
                      width: 62,
                      height: 72,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Case Neumorphique
                          NeumorphicOtpBox(
                            digit: _digits[index],
                            isFocused: _activeFocusIndex == index && !_isSuccess,
                            isSuccess: _isSuccess,
                            isError: _isError,
                            scale: _boxScales[index],
                            onTap: () {
                              setState(() => _activeFocusIndex = index);
                              _focusNodes[index].requestFocus();
                            },
                          ),

                          // Champ de saisie invisible pour capter le clavier
                          Opacity(
                            opacity: 0.0,
                            child: TextField(
                              focusNode: _focusNodes[index],
                              keyboardType: TextInputType.number,
                              maxLength: 1,
                              onChanged: (val) {
                                if (val.isNotEmpty) {
                                  _onDigitEntered(index, val);
                                } else {
                                  _onBackspacePressed(index);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              // ── Animation Checkmark Lottie de validation réussie ──
              if (_isSuccess) ...[
                const SizedBox(height: 16),
                const Center(
                  child: AppNetworkLottie(
                    url: AppLottieRegistry.successCheckmark,
                    width: 120,
                    height: 120,
                    repeat: false,
                    fallbackIcon: Icons.check_circle_rounded,
                    fallbackColor: Color(0xFF2ECC71),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // ── Notification Toast d'information ou de succès ──
              if (_toastMessage != null) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: _isToastSuccess
                        ? const Color(0xFF2ECC71).withOpacity(0.12)
                        : const Color(0xFFFF5A6E).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _isToastSuccess
                          ? const Color(0xFF2ECC71)
                          : const Color(0xFFFF5A6E),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _toastMessage!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _isToastSuccess
                          ? const Color(0xFF1E824C)
                          : const Color(0xFFD63031),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Compte à Rebours Dynamique ("Compte à rebours : 0:00:20") ──
              Center(
                child: Text(
                  'Compte à rebours : ${_formatTimerText()}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _getTimerColor(),
                    letterSpacing: 0.2,
                  ),
                ),
              ),

              const Spacer(),

              // ── Bouton d'Action "Renvoyer" (Pêche / Orange Verbatim image_5.png) ──
              ScaleTransition(
                scale: _buttonBounceScale,
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFFA07A), // Teinte pêche claire exacte
                        Color(0xFFFF8A65), // Teinte orange douce
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55FF8A65),
                        blurRadius: 16,
                        spreadRadius: 1,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: _handleResendAction,
                      child: const Center(
                        child: Text(
                          'Renvoyer',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
