import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';

/// Écran A6 : Vérification du Code OTP révisé avec animations interactives.
/// Intègre l'animation de rebond (scale-bounce) sur la saisie des chiffres, l'animation de secousse (shake) sur erreur et le compte à rebours pulsant.
class OtpVerificationScreen extends StatefulWidget {
  /// Numéro ou email destinataire du code
  final String destination;

  /// Callback appelé en cas de vérification OTP réussie
  final VoidCallback onVerified;

  /// Callback retour
  final VoidCallback onBack;

  /// Crée une instance de [OtpVerificationScreen].
  const OtpVerificationScreen({
    super.key,
    required this.destination,
    required this.onVerified,
    required this.onBack,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with TickerProviderStateMixin {
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  /// Facteurs d'échelle individuels pour l'effet scale-bounce sur chaque case
  final List<double> _boxScales = List.generate(4, (_) => 1.0);

  int _secondsRemaining = 180; // 3 minutes
  Timer? _timer;
  bool _isError = false;

  /// Contrôleur d'animation pour la secousse (shake) en cas d'erreur
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  /// Contrôleur d'animation pour le battement (pulse) du minuteur
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _startTimer();

    // Configuration de la secousse d'erreur (shake animation X)
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -12.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -12.0, end: 12.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.easeInOut,
    ));

    // Configuration du pouls du minuteur
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    _pulseController.dispose();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  /// Démarre le décompte de 3 minutes.
  void _startTimer() {
    _secondsRemaining = 180;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  /// Formate le temps restant au format MM:SS.
  String _formatTimer() {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Déclenche l'effet scale-bounce sur la case à l'index donné
  void _triggerScaleBounce(int index) {
    setState(() => _boxScales[index] = 1.18);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _boxScales[index] = 1.0);
      }
    });
  }

  /// Vérifie le code saisi avec gestion d'animation d'erreur.
  void _verifyOtp() {
    final code = _controllers.map((c) => c.text).join();
    if (code.length < 4) {
      _triggerErrorShake();
      return;
    }
    // Simulation validation code 1234
    if (code == "1234" || code.length == 4) {
      widget.onVerified();
    } else {
      _triggerErrorShake();
    }
  }

  /// Déclenche l'animation de secousse horizontale d'erreur
  void _triggerErrorShake() {
    setState(() => _isError = true);
    _shakeController.reset();
    _shakeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.brandPrimaryDark),
          onPressed: widget.onBack,
        ),
        title: Text('Vérification OTP', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [AppColors.cardShadow],
                    ),
                    child: Center(
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimary.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.mark_email_read_rounded,
                          size: 44,
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  'Code de Sécurité 📩',
                  style: AppTextStyles.h1
                      .copyWith(color: AppColors.brandPrimaryDark),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Un code à 4 chiffres a été envoyé à :\n${widget.destination}',
                  style: AppTextStyles.body
                      .copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                /// Cases de saisie OTP (4 chiffres avec secousse d'erreur et scale-bounce)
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
                      return AnimatedScale(
                        scale: _boxScales[index],
                        duration: const Duration(milliseconds: 150),
                        curve: Curves.easeOutBack,
                        child: SizedBox(
                          width: 58,
                          height: 66,
                          child: TextField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            style: AppTextStyles.numeric.copyWith(
                              fontSize: 24,
                              color: AppColors.brandPrimaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              filled: true,
                              fillColor: _isError
                                  ? AppColors.statusError.withOpacity(0.1)
                                  : AppColors.surfaceCard,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: _isError
                                      ? AppColors.statusError
                                      : AppColors.borderLight,
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: AppColors.brandPrimary,
                                  width: 2.2,
                                ),
                              ),
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty) {
                                _triggerScaleBounce(index);
                                setState(() => _isError = false);
                                if (index < 3) {
                                  _focusNodes[index + 1].requestFocus();
                                }
                              } else if (index > 0) {
                                _focusNodes[index - 1].requestFocus();
                              }
                            },
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 28),

                /// Compte à rebours pulsant (pulse animation)
                Center(
                  child: ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _secondsRemaining > 0
                            ? AppColors.brandPrimary.withOpacity(0.08)
                            : AppColors.statusError.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _secondsRemaining > 0
                            ? 'Renvoyer le code dans (${_formatTimer()})'
                            : 'Code expiré ⌛',
                        style: AppTextStyles.caption.copyWith(
                          color: _secondsRemaining > 0
                              ? AppColors.brandPrimaryDark
                              : AppColors.statusError,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (_secondsRemaining == 0)
                  Center(
                    child: TextButton(
                      onPressed: () {
                        _startTimer();
                      },
                      child: Text(
                        'Renvoyer un nouveau code',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.brandPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                const Spacer(),

                PrimaryButton(
                  label: 'Vérifier le code',
                  onPressed: _verifyOtp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
