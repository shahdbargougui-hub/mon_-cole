import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/chat_models.dart';
import 'widgets/chat_list_screen.dart';
import 'widgets/chat_thread_screen.dart';

/// Composant conteneur principal de la messagerie instantanée Mon École.
/// Gère la mise en page responsive (mode bureau à deux volets vs mode mobile avec empilement d'écrans)
/// et fournit des barres d'outils de test pour basculer directement entre les 5 états demandés.
class ResponsiveChatView extends StatefulWidget {
  final ChatRole role;
  final VoidCallback? onBackToHome;
  final String? initialConversationId;

  /// Constructeur de [ResponsiveChatView].
  /// 
  /// @param role Rôle de l'utilisateur actif (Professeur ou Parent).
  /// @param onBackToHome Callback optionnel pour retourner au tableau de bord.
  /// @param initialConversationId Identifiant de la conversation à ouvrir par défaut.
  const ResponsiveChatView({
    super.key,
    required this.role,
    this.onBackToHome,
    this.initialConversationId,
  });

  @override
  State<ResponsiveChatView> createState() => _ResponsiveChatViewState();
}

class _ResponsiveChatViewState extends State<ResponsiveChatView> {
  // Liste des conversations de démonstration
  late List<ChatConversation> _conversations;
  
  // Maps des messages par identifiant de conversation
  late Map<String, List<ChatMessage>> _threadMessages;

  String? _selectedConvId;
  bool _isPeerTyping = false;
  bool _isLoadingThread = false;
  bool _showEmptyThread = false;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _selectedConvId = widget.initialConversationId ?? (_conversations.isNotEmpty ? _conversations.first.id : null);
  }

  /// Initialise le jeu de données de test couvrant l'ensemble des cas d'utilisation du cahier des charges.
  void _loadMockData() {
    if (widget.role == ChatRole.professeur) {
      _conversations = [
        const ChatConversation(
          id: 'conv_1',
          contactName: 'Mme. Amina Ben Ammar',
          subtitle: 'Élève : Youssef (5ème A)',
          avatarUrl: 'A',
          phone: '+216 98 123 456',
          lastMessage: 'Bonjour professeur, Youssef sera absent demain pour RDV médical.',
          timeLabel: '10:14',
          unreadCount: 1,
          hasMicIcon: true,
          isOnline: true,
        ),
        const ChatConversation(
          id: 'conv_2',
          contactName: 'M. Karim Triki',
          subtitle: 'Élève : Amina (5ème A)',
          avatarUrl: 'K',
          phone: '+216 22 987 654',
          lastMessage: 'Merci pour les explications sur le devoir de mathématiques !',
          timeLabel: 'Hier',
          unreadCount: 0,
          isOnline: false,
        ),
        const ChatConversation(
          id: 'conv_3',
          contactName: 'Mme. Leila Gharbi',
          subtitle: 'Élève : Omar (5ème A)',
          avatarUrl: 'L',
          phone: '+216 55 444 333',
          lastMessage: 'Avertissement système : Échange modéré automatiquement.',
          timeLabel: '12-Aug',
          unreadCount: 0,
          isOnline: false,
        ),
      ];

      _threadMessages = {
        'conv_1': [
          const ChatMessage(
            id: 'm1',
            conversationId: 'conv_1',
            senderId: 'parent_1',
            text: 'Bonjour professeur, Youssef sera absent demain matin pour un rendez-vous médical important.',
            timestamp: '10:14',
            dateLabel: 'Aujourd\'hui',
            isSentByMe: false,
            hasMicIcon: true,
          ),
          const ChatMessage(
            id: 'm2',
            conversationId: 'conv_1',
            senderId: 'prof_1',
            text: 'Bonjour Mme. Ben Ammar, c\'est bien noté. Pensez à m\'envoyer le justificatif à son retour.',
            timestamp: '10:20',
            isSentByMe: true,
            isSending: false,
          ),
        ],
        'conv_2': [
          const ChatMessage(
            id: 'm3',
            conversationId: 'conv_2',
            senderId: 'prof_1',
            text: 'Voici les exercices de révision pour le contrôle de jeudi.',
            timestamp: '16:00',
            dateLabel: 'Hier',
            isSentByMe: true,
          ),
          const ChatMessage(
            id: 'm4',
            conversationId: 'conv_2',
            senderId: 'parent_2',
            text: 'Merci pour les explications sur le devoir de mathématiques !',
            timestamp: '16:15',
            isSentByMe: false,
          ),
        ],
        'conv_3': [
          const ChatMessage(
            id: 'm5',
            conversationId: 'conv_3',
            senderId: 'parent_3',
            text: 'Pouvez-vous me donner votre numéro de téléphone personnel en direct ?',
            timestamp: '09:30',
            dateLabel: '12 Août 2026',
            isSentByMe: false,
            isFlagged: true, // Message sous modération (bordure rouge)
          ),
          const ChatMessage(
            id: 'm6',
            conversationId: 'conv_3',
            senderId: 'system',
            text: 'Le système anti-fraude a bloqué le partage de coordonnées personnelles directes. Veuillez conserver les échanges sur la plateforme officielle Mon École.',
            timestamp: '09:30',
            isSentByMe: false,
            isSystemWarning: true, // Bulle d'avertissement avec icône de bouclier
          ),
        ],
      };
    } else {
      // Espace Parent (Indigo Accent)
      _conversations = [
        const ChatConversation(
          id: 'conv_10',
          contactName: 'Mme. Salma Ben Ali',
          subtitle: 'Enseignante : Mathématiques',
          avatarUrl: 'S',
          phone: '+216 71 555 111',
          lastMessage: 'Merci pour votre message, Youssef progresse très bien !',
          timeLabel: '10:45',
          unreadCount: 0,
          isOnline: true,
        ),
        const ChatConversation(
          id: 'conv_11',
          contactName: 'M. Hedi Kallel',
          subtitle: 'Enseignant : Langue Arabe',
          avatarUrl: 'H',
          phone: '+216 71 888 999',
          lastMessage: 'Pouvez-vous vérifier qu\'il ait révisé la leçon 4 ?',
          timeLabel: 'Hier',
          unreadCount: 2,
          isOnline: false,
        ),
      ];

      _threadMessages = {
        'conv_10': [
          const ChatMessage(
            id: 'pm1',
            conversationId: 'conv_10',
            senderId: 'prof_salma',
            text: 'Bonjour, Youssef a très bien réussi son évaluation d\'algèbre.',
            timestamp: '09:15',
            dateLabel: 'Aujourd\'hui',
            isSentByMe: false,
          ),
          const ChatMessage(
            id: 'pm2',
            conversationId: 'conv_10',
            senderId: 'parent_me',
            text: 'Merci professeur, nous sommes ravis de l\'apprendre !',
            timestamp: '10:30',
            isSentByMe: true,
          ),
          const ChatMessage(
            id: 'pm3',
            conversationId: 'conv_10',
            senderId: 'prof_salma',
            text: 'Merci pour votre message, Youssef progresse très bien !',
            timestamp: '10:45',
            isSentByMe: false,
          ),
        ],
        'conv_11': [
          const ChatMessage(
            id: 'pm4',
            conversationId: 'conv_11',
            senderId: 'prof_hedi',
            text: 'Pouvez-vous vérifier qu\'il ait révisé la leçon 4 ?',
            timestamp: '14:20',
            dateLabel: 'Hier',
            isSentByMe: false,
          ),
        ],
      };
    }
  }

  /// Active un mode de test rapide pour prévisualiser instantanément l'un des 5 scénarios demandés.
  /// 
  /// @param scenarioIndex Numéro du scénario (1: Liste, 2: Thread normal, 3: Saisie, 4: Vide, 5: Modération).
  void _switchScenario(int scenarioIndex) {
    setState(() {
      _showEmptyThread = false;
      _isLoadingThread = false;

      switch (scenarioIndex) {
        case 1: // Liste des conversations
          _selectedConvId = null;
          _isPeerTyping = false;
          break;
        case 2: // Fil normal
          _selectedConvId = _conversations.first.id;
          _isPeerTyping = false;
          break;
        case 3: // Saisie en cours (Animation Lottie dots)
          _selectedConvId = _conversations.first.id;
          _isPeerTyping = true;
          break;
        case 4: // État vide
          _selectedConvId = 'empty_conv';
          _showEmptyThread = true;
          _isPeerTyping = false;
          break;
        case 5: // Modération & alerte système (Message bordure rouge + Bouclier)
          // Ouvre la conversation avec message modéré
          if (widget.role == ChatRole.professeur) {
            _selectedConvId = 'conv_3';
          } else {
            // Ajoute temporairement le cas de modération dans la conv parent
            _selectedConvId = 'conv_10';
            _threadMessages['conv_10'] = [
              ..._threadMessages['conv_10']!,
              const ChatMessage(
                id: 'mod_flag',
                conversationId: 'conv_10',
                senderId: 'parent_me',
                text: 'Veuillez me contacter sur mon e-mail privé exemple@gmail.com',
                timestamp: 'Maintenant',
                isSentByMe: true,
                isFlagged: true,
              ),
              const ChatMessage(
                id: 'mod_warn',
                conversationId: 'conv_10',
                senderId: 'system',
                text: 'Alerte Système Anti-Fraude : Échange d\'informations de contact externes détecté. La modération IA surveille cette discussion.',
                timestamp: 'Maintenant',
                isSentByMe: false,
                isSystemWarning: true,
              ),
            ];
          }
          _isPeerTyping = false;
          break;
      }
    });
  }

  /// Envoie un nouveau message dans le fil actuellement sélectionné.
  /// 
  /// @param text Contenu textuel saisi par l'utilisateur.
  void _handleSendMessage(String text) {
    if (_selectedConvId == null || _showEmptyThread) return;

    final newMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: _selectedConvId!,
      senderId: 'me',
      text: text,
      timestamp: '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      isSentByMe: true,
      isSending: false,
    );

    setState(() {
      if (!_threadMessages.containsKey(_selectedConvId)) {
        _threadMessages[_selectedConvId!] = [];
      }
      _threadMessages[_selectedConvId!]!.add(newMsg);

      // Met à jour l'aperçu du dernier message dans la liste
      final index = _conversations.indexWhere((c) => c.id == _selectedConvId);
      if (index != -1) {
        final current = _conversations[index];
        _conversations[index] = ChatConversation(
          id: current.id,
          contactName: current.contactName,
          subtitle: current.subtitle,
          avatarUrl: current.avatarUrl,
          phone: current.phone,
          lastMessage: text,
          timeLabel: 'Maintenant',
          unreadCount: 0,
          hasMicIcon: current.hasMicIcon,
          isOnline: current.isOnline,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentConv = _showEmptyThread
        ? null
        : _conversations.firstWhere(
            (c) => c.id == _selectedConvId,
            orElse: () => _conversations.first,
          );

    final currentMessages = _showEmptyThread
        ? <ChatMessage>[]
        : (_threadMessages[_selectedConvId] ?? []);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Barre de raccourcis pour tester instantanément les 5 scénarios ──
            _buildScenarioTesterBar(),

            // ── Corps de l'application (Bureau à deux volets vs Mobile) ───────
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWideScreen = constraints.maxWidth >= 700;

                  if (isWideScreen) {
                    // MODE BUREAU (Layout à deux volets comme macOS Messages)
                    return Row(
                      children: [
                        // Volet gauche : Liste des conversations (Largeur fixe ~340px)
                        SizedBox(
                          width: 340,
                          child: ChatListScreen(
                            conversations: _conversations,
                            selectedConversationId: _selectedConvId,
                            onSelectConversation: (conv) {
                              setState(() {
                                _selectedConvId = conv.id;
                                _showEmptyThread = false;
                              });
                            },
                            role: widget.role,
                          ),
                        ),
                        const VerticalDivider(width: 1, color: Color(0xFFF1F5F9)),

                        // Volet droit : Fil de discussion
                        Expanded(
                          child: ChatThreadScreen(
                            conversation: currentConv,
                            messages: currentMessages,
                            isTyping: _isPeerTyping,
                            isLoading: _isLoadingThread,
                            role: widget.role,
                            onSendMessage: _handleSendMessage,
                          ),
                        ),
                      ],
                    );
                  } else {
                    // MODE MOBILE (Écrans séparés empilables avec navigation)
                    if (_selectedConvId != null && !_showEmptyThread) {
                      return ChatThreadScreen(
                        conversation: currentConv,
                        messages: currentMessages,
                        isTyping: _isPeerTyping,
                        isLoading: _isLoadingThread,
                        role: widget.role,
                        onBack: () => setState(() => _selectedConvId = null),
                        onSendMessage: _handleSendMessage,
                      );
                    }

                    return ChatListScreen(
                      conversations: _conversations,
                      selectedConversationId: _selectedConvId,
                      onSelectConversation: (conv) {
                        setState(() {
                          _selectedConvId = conv.id;
                          _showEmptyThread = false;
                        });
                      },
                      role: widget.role,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit la barre de sélecteur de scénarios pour faciliter les vérifications visuelles.
  /// 
  /// @return Widget La barre de boutons de test rapides stylisée (Style Figma).
  Widget _buildScenarioTesterBar() {
    final roleAccent = widget.role == ChatRole.professeur
        ? const Color(0xFF7C4DFF)
        : const Color(0xFF3F51B5);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Mode Démo :',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF475569),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _buildScenarioChip('1. Liste', () => _switchScenario(1), roleAccent, _selectedConvId == null && !_showEmptyThread),
            _buildScenarioChip('2. Fil Normal', () => _switchScenario(2), roleAccent, _selectedConvId == _conversations.first.id && !_isPeerTyping),
            _buildScenarioChip('3. Saisie Lottie', () => _switchScenario(3), roleAccent, _isPeerTyping),
            _buildScenarioChip('4. État Vide', () => _switchScenario(4), roleAccent, _showEmptyThread),
            _buildScenarioChip('5. Modération IA', () => _switchScenario(5), roleAccent, _selectedConvId == 'conv_3' || _threadMessages['conv_10']?.any((m) => m.isFlagged) == true),
          ],
        ),
      ),
    );
  }

  /// Helper pour générer un badge de basculement de scénario de test.
  /// 
  /// @param label Libellé affiché sur le bouton.
  /// @param onTap Fonction de rappel lors du clic.
  /// @param color Couleur d'accentuation.
  /// @param isActive Vrai si ce scénario est actif.
  /// @return Widget Le conteneur du bouton pill.
  Widget _buildScenarioChip(String label, VoidCallback onTap, Color color, bool isActive) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? color : color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive ? color : color.withOpacity(0.25),
              width: 1,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: isActive ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}
