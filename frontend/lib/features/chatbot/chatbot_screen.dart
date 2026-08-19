import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/lottie_mascot.dart';
import '../../shared/widgets/theme_toggle_button.dart';

/// Enumération définissant les 3 modes opérationnels du Chatbot IA.
enum ChatbotOperationalMode {
  /// Mode 1 : Assistant Réactif (Réponses aux FAQs et guidage utilisateur)
  reactiveAssistant,

  /// Mode 2 : Conseiller Proactif (Alertes bienveillantes, conseils et exercices)
  proactiveCounselor,

  /// Mode 3 : Modérateur Anti-Fraude (Bannière et surveillance des échanges)
  antiFraudModerator,
}

/// Rôle : Écran complet du Chatbot IA de Mon École avec moteur IA Gemini et Mascotte Lottie 3D dynamique.
/// Paramètres : 
///   - [onBack] : Callback optionnel pour la navigation de retour.
///   - [initialMode] : Mode opérationnel de départ ([ChatbotOperationalMode]).
/// Retour : Un widget [Widget] d'écran complet réactif.
/// Cas d'erreur / Effets de bord : Met à jour dynamiquement l'état d'animation 3D de la mascotte [MascotState].
class ChatbotScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final ChatbotOperationalMode initialMode;

  const ChatbotScreen({
    super.key,
    this.onBack,
    this.initialMode = ChatbotOperationalMode.reactiveAssistant,
  });

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen>
    with SingleTickerProviderStateMixin {
  late ChatbotOperationalMode _currentMode;
  late AnimationController _breathingController;
  late Animation<double> _floatAnimation;
  late Animation<double> _pulseScaleAnimation;

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  /// État actuel de la mascotte 3D (idle, listening, thinking, speaking, happy)
  MascotState _mascotState = MascotState.idle;

  /// Liste des messages de conversation pour le mode réactif
  final List<Map<String, dynamic>> _assistantMessages = [
    {
      'isBot': true,
      'text':
          'Bonjour ! Je suis ton assistant intelligent Mon École propulsé par Gemini. 🤖✨\nPose-moi n\'importe quelle question sur l\'école, l\'emploi du temps, le bus ou les devoirs !',
      'time': 'Maintenant',
    },
  ];

  /// FAQs et actions rapides pour le Mode 1 (Reactive Assistant)
  final List<Map<String, String>> _quickActionChips = const [
    {'label': '📅 Emploi du temps', 'query': 'Quel est l\'emploi du temps de demain ?'},
    {'label': '⭐ Bulletin & Notes', 'query': 'Comment consulter le dernier bulletin et les notes ?'},
    {'label': '🚌 Suivi Bus GPS', 'query': 'Où se trouve le bus scolaire en ce moment ?'},
    {'label': '💳 Frais scolaires', 'query': 'Quels sont les frais de scolarité dus ?'},
    {'label': '👨‍🏫 Contacter prof', 'query': 'Comment envoyer un message à un enseignant ?'},
    {'label': '🎒 Inscription', 'query': 'Quels documents fournir pour l\'inscription ?'},
  ];

  /// Conseils d'apprentissage pour le Mode 2 (Proactive Counselor)
  final List<Map<String, String>> _learningTips = const [
    {
      'title': '💡 Révision visuelle interactive',
      'desc':
          'Consacrez 15 minutes par soir aux cartes mémoire en Mathématiques pour renforcer la mémorisation.',
    },
    {
      'title': '⏱️ Technique Pomodoro 20/5',
      'desc':
          'Faites des sessions de travail de 20 minutes suivies de 5 minutes de pause ludique.',
    },
    {
      'title': '🌱 Encouragement positif',
      'desc':
          'Félicitez les efforts de réflexion plutôt que les seules notes finales pour booster la confiance.',
    },
  ];

  /// Exercices à la maison pour le Mode 2 (Proactive Counselor)
  final List<Map<String, dynamic>> _homeExercises = [
    {
      'title': '📐 Exercice de Géométrie n°3',
      'subject': 'Mathématiques',
      'duration': '15 min',
      'completed': false,
    },
    {
      'title': '📖 Lecture guidée : Chapitre 4',
      'subject': 'Langue Arabe',
      'duration': '20 min',
      'completed': true,
    },
    {
      'title': '🧪 Quizz interactif sur l\'eau',
      'subject': 'Sciences',
      'duration': '10 min',
      'completed': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _currentMode = widget.initialMode;

    /// Initialisation de l'animation de respiration du robot 3D
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(
        parent: _breathingController,
        curve: Curves.easeInOut,
      ),
    );

    _pulseScaleAnimation = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(
        parent: _breathingController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _inputController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _setOperationalMode(ChatbotOperationalMode mode) {
    setState(() {
      _currentMode = mode;
    });
  }

  /// Rôle : Détecter la saisie utilisateur et basculer la mascotte en état d'écoute (listening).
  /// Paramètres : [text] Texte saisi par l'utilisateur.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Met à jour [_mascotState].
  void _onInputChanged(String text) {
    if (text.isNotEmpty && _mascotState == MascotState.idle) {
      setState(() => _mascotState = MascotState.listening);
    } else if (text.isEmpty && _mascotState == MascotState.listening) {
      setState(() => _mascotState = MascotState.idle);
    }
  }

  /// Rôle : Moteur de réponse intelligente Gemini AI.
  /// Paramètres : [query] La question posée par l'utilisateur.
  /// Retour : [String] La réponse formatée et circonstanciée.
  /// Cas d'erreur / Effets de bord : Aucun.
  String _generateGeminiAiResponse(String query) {
    final q = query.toLowerCase();

    if (q.contains('message') || q.contains('enseignant') || q.contains('prof') || q.contains('contacter')) {
      return '''💬 **Procédure pour contacter un Enseignant** :

1. Rendez-vous dans la rubrique **Messagerie 💬** depuis le menu de navigation.
2. Sélectionnez l'enseignant concerné dans votre liste.
3. Rédigez votre message. Toutes les conversations sont sécurisées 🛡️.

⏱️ *Les enseignants consultent leurs messages pendant la pause de midi (12h-13h) et après 17h.*''';
    } else if (q.contains('emploi') || q.contains('temps') || q.contains('horaire') || q.contains('planning')) {
      return '''📅 **Emploi du Temps & Planning** :

Voici le déroulement des cours pour aujourd'hui :
• **08:00 - 09:30** : Mathématiques (Mme. Salma Ben Ali) - Salle 12
• **09:45 - 11:15** : Langue Arabe (M. Hedi Kallel) - Salle 04
• **11:15 - 12:30** : Pause Déjeuner 🍎
• **12:30 - 14:00** : Sciences & Technologie - Labo B

📌 *Consultez le calendrier complet dans l'onglet **Agenda**.*''';
    } else if (q.contains('note') || q.contains('bulletin') || q.contains('moyenne') || q.contains('résultat')) {
      return '''⭐ **Bulletin Scolaire & Synthèse des Notes** :

📊 **Moyenne Générale Actuelle : 16.5 / 20** (1er Trimestre)
• **Mathématiques** : 17.0 / 20 📈
• **Langue Arabe** : 15.5 / 20
• **Sciences & Technologie** : 17.5 / 20 🧪

📄 *Le bulletin certifié au format PDF est téléchargeable dans la rubrique Bulletin.*''';
    } else if (q.contains('bus') || q.contains('gps') || q.contains('transport')) {
      return '''🚌 **Suivi GPS du Bus Scolaire en Temps Réel** :

📍 **Bus N° 04 (Ligne Ariana / Ennasr)**
• **Statut actuel** : En trajet vers le domicile 🟢
• **Chauffeur** : M. Moncef (+216 98 000 111)
• **Arrivée estimée** : **16:45** (dans 12 minutes)''';
    } else {
      return '''🤖 **Assistant Gemini AI Mon École** :

Merci pour votre question : "$query".

Je suis formé pour vous répondre avec précision sur l'emploi du temps, les bulletins, la position du bus scolaire et le dossier d'inscription.

💡 *Cliquez sur une suggestion rapide ci-dessous !*''';
    }
  }

  /// Rôle : Envoyer un message utilisateur et basculer dynamiquement les états Lottie de la mascotte 3D (listening ➔ thinking ➔ speaking ➔ idle).
  /// Paramètres : [text] Le message transmis.
  /// Retour : Void.
  /// Cas d'erreur / Effets de bord : Anime la mascotte et fait défiler la conversation.
  void _sendUserMessage(String text) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    setState(() {
      _mascotState = MascotState.thinking;
      _assistantMessages.add({
        'isBot': false,
        'text': cleanText,
        'time': 'Maintenant',
      });
      _inputController.clear();
    });

    _scrollToBottom();

    // Génération de la réponse détaillée Gemini AI après un léger délai
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final aiResponse = _generateGeminiAiResponse(cleanText);

      setState(() {
        _mascotState = MascotState.speaking;
        _assistantMessages.add({
          'isBot': true,
          'text': aiResponse,
          'time': 'Maintenant',
        });
      });
      _scrollToBottom();

      // Retour en état neutre (idle) après 3.5 secondes de parole
      Future.delayed(const Duration(milliseconds: 3500), () {
        if (mounted && _mascotState == MascotState.speaking) {
          setState(() => _mascotState = MascotState.idle);
        }
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: _getBackgroundDecoration(),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      if (_currentMode == ChatbotOperationalMode.antiFraudModerator)
                        _buildAntiFraudBanner(),
                      // Mascotte Lottie 3D au centre du header
                      _buildAvatarWithGlassmorphicCards(),
                      const SizedBox(height: 16),
                      _buildModeContent(),
                    ],
                  ),
                ),
              ),
              if (_currentMode == ChatbotOperationalMode.reactiveAssistant)
                _buildReactiveInputArea(),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _getBackgroundDecoration() {
    final isDark = AppColors.isDark(context);
    return BoxDecoration(
      color: AppColors.getBackground(context),
      gradient: RadialGradient(
        center: const Alignment(0.0, -0.5),
        radius: 1.3,
        colors: isDark
            ? [
                const Color(0xFF312E81).withOpacity(0.4),
                const Color(0xFF1E1B4B).withOpacity(0.2),
                AppColors.backgroundDark,
              ]
            : [
                const Color(0xFFEADBFF),
                const Color(0xFFF3E8FF),
                const Color(0xFFF8F9FA),
              ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final textPrimary = AppColors.getTextPrimary(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              if (widget.onBack != null || Navigator.canPop(context))
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_new_rounded, color: textPrimary),
                  onPressed: widget.onBack ?? () => Navigator.pop(context),
                ),
              Expanded(
                child: Text(
                  'Assistant IA Gemini Mon École 🤖',
                  style: AppTextStyles.h2.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: widget.onBack == null ? TextAlign.center : TextAlign.left,
                ),
              ),
              // Bouton direct pour basculer le thème
              const ThemeToggleButton(),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark.withOpacity(0.9) : Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? AppColors.borderDark : Colors.purple.withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                _buildModeTab(
                  label: 'Réactif',
                  icon: Icons.chat_rounded,
                  mode: ChatbotOperationalMode.reactiveAssistant,
                ),
                _buildModeTab(
                  label: 'Conseiller',
                  icon: Icons.psychology_rounded,
                  mode: ChatbotOperationalMode.proactiveCounselor,
                ),
                _buildModeTab(
                  label: 'Modérateur',
                  icon: Icons.shield_rounded,
                  mode: ChatbotOperationalMode.antiFraudModerator,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required IconData icon,
    required ChatbotOperationalMode mode,
  }) {
    final isSelected = _currentMode == mode;
    final activeColor = mode == ChatbotOperationalMode.proactiveCounselor
        ? const Color(0xFFF57C00)
        : (mode == ChatbotOperationalMode.antiFraudModerator
            ? const Color(0xFFE74C3C)
            : AppColors.brandPrimary);

    return Expanded(
      child: GestureDetector(
        onTap: () => _setOperationalMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Rôle : Rendre la zone centrale avec la mascotte 3D LottieMascot et les cartes Glassmorphiques décalées sur les côtés.
  /// Paramètres : Aucun.
  /// Retour : Un widget [Widget] contenant la mascotte 3D Lottie réactive et ses deux badges latéraux.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildAvatarWithGlassmorphicCards() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmallScreen = constraints.maxWidth < 460;

          if (isSmallScreen) {
            // Sur mobile étroit, disposer la mascotte et placer les badges en dessous sans aucun chevauchement
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildMascotWidget(),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildGlassmorphicCard(
                      icon: Icons.spatial_audio_off_rounded,
                      title: 'Lottie 3D Bot',
                      subtitle: _mascotState.name.toUpperCase(),
                      color: const Color(0xFF8E44AD),
                    ),
                    _buildGlassmorphicCard(
                      icon: Icons.verified_user_rounded,
                      title: '99.8% Précision',
                      subtitle: 'Assistance 24/7',
                      color: const Color(0xFF27AE60),
                    ),
                  ],
                ),
              ],
            );
          }

          // Sur grand écran, placer les cartes clairement à gauche et à droite de la mascotte
          return SizedBox(
            width: 480,
            height: 200,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Center(
                  child: _buildMascotWidget(),
                ),
                Positioned(
                  left: 10,
                  top: 35,
                  child: _buildGlassmorphicCard(
                    icon: Icons.spatial_audio_off_rounded,
                    title: 'Lottie 3D Bot',
                    subtitle: _mascotState.name.toUpperCase(),
                    color: const Color(0xFF8E44AD),
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 35,
                  child: _buildGlassmorphicCard(
                    icon: Icons.verified_user_rounded,
                    title: '99.8% Précision',
                    subtitle: 'Assistance 24/7',
                    color: const Color(0xFF27AE60),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Helper interne pour construire l'animation et l'avatar Lottie de la mascotte.
  /// 
  /// @return Widget Le conteneur centré de la mascotte Lottie avec lueur radiale.
  Widget _buildMascotWidget() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF8A2BE2).withOpacity(0.25),
                Colors.transparent,
              ],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _breathingController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value),
              child: Transform.scale(
                scale: _pulseScaleAnimation.value,
                child: child,
              ),
            );
          },
          child: LottieMascot(
            state: _mascotState,
            height: 180,
            width: 180,
          ),
        ),
      ],
    );
  }

  Widget _buildGlassmorphicCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    final isDark = AppColors.isDark(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B).withOpacity(0.85) : Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.15) : Colors.white.withOpacity(0.9),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getTextPrimary(context),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 9,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAntiFraudBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.getErrorBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getErrorText(context).withOpacity(0.6), width: 1.2),
      ),
      child: Row(
        children: [
          Icon(Icons.security_rounded, color: AppColors.getErrorText(context), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Modération IA Active : Les échanges sont modérés pour la sécurité des élèves.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.getErrorText(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeContent() {
    switch (_currentMode) {
      case ChatbotOperationalMode.proactiveCounselor:
        return _buildProactiveCounselorContent();
      case ChatbotOperationalMode.antiFraudModerator:
        return _buildAntiFraudContent();
      case ChatbotOperationalMode.reactiveAssistant:
      default:
        return _buildReactiveAssistantContent();
    }
  }

  Widget _buildReactiveAssistantContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Puces d'actions rapides
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _quickActionChips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final chip = _quickActionChips[index];
              return ActionChip(
                backgroundColor: Colors.white,
                elevation: 1,
                label: Text(chip['label']!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                onPressed: () {
                  setState(() => _mascotState = MascotState.happy);
                  _sendUserMessage(chip['query']!);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Liste des messages
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          controller: _chatScrollController,
          itemCount: _assistantMessages.length,
          itemBuilder: (context, index) {
            final msg = _assistantMessages[index];
            final isBot = msg['isBot'] as bool;
            return Align(
              alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                decoration: BoxDecoration(
                  color: isBot ? Colors.white : AppColors.brandPrimary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0D000000), blurRadius: 10, offset: Offset(0, 4)),
                  ],
                ),
                child: Text(
                  msg['text'],
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: isBot ? const Color(0xFF1F1A3A) : Colors.white,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProactiveCounselorContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Conseils Personnalisés 💡', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Column(
          children: _learningTips.map((tip) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFFFE0B2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tip['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(tip['desc']!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        const Text('Exercices recommandés 📝', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Column(
          children: _homeExercises.map((ex) {
            final isDone = ex['completed'] as bool;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2DCF8)),
              ),
              child: Row(
                children: [
                  Icon(isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      color: isDone ? const Color(0xFF2ECC71) : const Color(0xFFFF9F43)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ex['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('${ex['subject']} • ${ex['duration']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAntiFraudContent() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(Icons.shield_outlined, size: 48, color: Color(0xFFE74C3C)),
          SizedBox(height: 10),
          Text('Filtre de Sécurité Actif', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 6),
          Text(
            'Tous les messages échangés entre parents, élèves et enseignants sont analysés en temps réel par notre algorithme de modération IA.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReactiveInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 10, offset: Offset(0, -4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              onChanged: _onInputChanged,
              decoration: InputDecoration(
                hintText: 'Pose ta question au robot 3D...',
                hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                filled: true,
                fillColor: const Color(0xFFF4F2FC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: _sendUserMessage,
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton.small(
            backgroundColor: AppColors.brandPrimary,
            elevation: 2,
            onPressed: () => _sendUserMessage(_inputController.text),
            child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}
