import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/chat_models.dart';
import '../../../shared/widgets/lottie_chat_widgets.dart';
import '../../../core/theme/colors.dart';

/// Composant du volet droit (ChatThreadScreen) affichant l'en-tête du contact,
/// le fil de discussion, la modération IA anti-fraude, et la barre d'entrée avec Lottie.
class ChatThreadScreen extends StatefulWidget {
  final ChatConversation? conversation;
  final List<ChatMessage> messages;
  final bool isTyping;
  final bool isLoading;
  final ChatRole role;
  final VoidCallback? onBack;
  final Function(String text)? onSendMessage;
  final VoidCallback? onInfoTap;

  /// Constructeur de [ChatThreadScreen].
  /// 
  /// @param conversation La conversation courante sélectionnée.
  /// @param messages La liste des messages échangeables dans le fil.
  /// @param isTyping Vrai si le correspondant est en train de saisir un message.
  /// @param isLoading Vrai si les messages sont en cours d'extraction.
  /// @param role Le rôle utilisateur (détermine la couleur des bulles d'envoi).
  /// @param onBack Callback d'action retour (pour la navigation mobile).
  /// @param onSendMessage Callback déclenché lors de l'envoi d'un message textuel.
  /// @param onInfoTap Callback pour l'icône d'informations ou d'options.
  const ChatThreadScreen({
    super.key,
    required this.conversation,
    required this.messages,
    this.isTyping = false,
    this.isLoading = false,
    required this.role,
    this.onBack,
    this.onSendMessage,
    this.onInfoTap,
  });

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _canSend = false;

  /// Retourne la couleur d'accentuation dynamique selon le rôle de l'utilisateur.
  /// 
  /// @return Color Violet pour Enseignant, Indigo pour Parent.
  Color get _accentColor {
    return widget.role == ChatRole.professeur
        ? const Color(0xFF7C4DFF) // Violet Professeur
        : const Color(0xFF3F51B5); // Indigo Parent
  }

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Met à jour l'état d'activation du bouton d'envoi selon la présence de texte.
  void _onTextChanged() {
    final hasText = _textController.text.trim().isNotEmpty;
    if (hasText != _canSend) {
      setState(() => _canSend = hasText);
    }
  }

  /// Déclenche l'envoi du message courant et fait défiler la liste vers le bas.
  void _handleSend() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    widget.onSendMessage?.call(text);
    _textController.clear();
    _scrollToBottom();
  }

  /// Fait défiler doucement le fil de messages vers le dernier élément.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.conversation == null) {
      return Container(
        color: Colors.white,
        child: const LottieEmptyState(
          title: 'Sélectionnez une discussion',
          message: 'Choisissez un contact dans la liste à gauche pour démarrer la conversation.',
        ),
      );
    }

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // ── En-tête du fil (Sans icônes de téléphone/vidéo) ──────────────────
          _buildThreadHeader(),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // ── Corps du fil de discussion ou état de chargement Lottie ─────────
          Expanded(
            child: widget.isLoading
                ? const LottieLoadingState()
                : widget.messages.isEmpty
                    ? const LottieEmptyState(
                        title: 'Aucun message pour l\'instant',
                        message: 'Envoyez un premier message pour démarrer l\'échange sécurisé.',
                      )
                    : _buildMessagesList(),
          ),

          // ── Zone de saisie inférieure ──────────────────────────────────────
          _buildInputBar(),
        ],
      ),
    );
  }

  /// Construit l'en-tête du fil de discussion sans bouton d'appel audio/vidéo.
  /// 
  /// @return Widget La barre supérieure personnalisée.
  /// Construit l'en-tête du fil de discussion avec statut en ligne et actions de modération.
  /// 
  /// @return Widget La barre supérieure ultra-stylisée (Figma / Engineering UI).
  Widget _buildThreadHeader() {
    final conv = widget.conversation!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        children: [
          if (widget.onBack != null) ...[
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 18),
              onPressed: widget.onBack,
              tooltip: 'Retour',
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF8FAFC),
                padding: const EdgeInsets.all(8),
              ),
            ),
            const SizedBox(width: 8),
          ],

          // Avatar du correspondant avec badge de statut en ligne
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      _accentColor.withOpacity(0.2),
                      _accentColor.withOpacity(0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.transparent,
                  child: Text(
                    conv.contactName.isNotEmpty ? conv.contactName[0] : '?',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _accentColor,
                    ),
                  ),
                ),
              ),
              if (conv.isOnline)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),

          // Nom, rôle, téléphone et statut
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        conv.contactName,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (conv.isOnline)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1FAE5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'En ligne',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF059669),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${conv.subtitle} • ${conv.phone}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Action d'information / sécurité avec conteneur stylisé
          Tooltip(
            message: 'Informations & Sécurité',
            child: InkWell(
              onTap: widget.onInfoTap ?? () {},
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Construit la liste de défilement des messages incluant la saisie Lottie et les avertissements système.
  /// 
  /// @return Widget La vue de liste de messages.
  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      itemCount: widget.messages.length + (widget.isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == widget.messages.length && widget.isTyping) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: LottieTypingIndicator(accentColor: _accentColor),
            ),
          );
        }

        final msg = widget.messages[index];

        return Column(
          children: [
            // Affichage facultatif du séparateur de jour ("Hier", "Aujourd'hui")
            if (msg.dateLabel != null) _buildDayDivider(msg.dateLabel!),

            // Si c'est un message système d'avertissement anti-fraude
            if (msg.isSystemWarning)
              _buildSystemWarningBubble(msg)
            else
              _buildMessageBubble(msg),
          ],
        );
      },
    );
  }

  /// Génère le composant visuel de séparateur de date dans le fil.
  /// 
  /// @param label Libellé de la date (ex: "Hier" ou "Aujourd'hui").
  /// @return Widget Le séparateur de jour centré.
  Widget _buildDayDivider(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          const Expanded(child: Divider(color: Color(0xFFE2E8F0), height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
          const Expanded(child: Divider(color: Color(0xFFE2E8F0), height: 1)),
        ],
      ),
    );
  }

  /// Construit la bulle d'un message standard (envoyé ou reçu) avec support du signalement anti-fraude.
  /// 
  /// @param msg L'objet message à restituer.
  /// @return Widget La bulle de message alignée avec timbre horaire.
  Widget _buildMessageBubble(ChatMessage msg) {
    final isMe = msg.isSentByMe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: isMe
                    ? LinearGradient(
                        colors: [
                          _accentColor,
                          HSLColor.fromColor(_accentColor).withLightness(
                            (HSLColor.fromColor(_accentColor).lightness - 0.07).clamp(0.0, 1.0),
                          ).toColor(),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isMe ? null : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isMe ? 20 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 20),
                ),
                // Bordure ROUGE en cas de message signalé par le système de modération
                border: msg.isFlagged
                    ? Border.all(color: const Color(0xFFEF4444), width: 2)
                    : isMe
                        ? null
                        : Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: msg.isFlagged
                        ? const Color(0x33EF4444)
                        : isMe
                            ? _accentColor.withOpacity(0.28)
                            : const Color(0x08000000),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bannière d'alerte si le message est suspect/signalé
                  if (msg.isFlagged) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFEF4444)),
                        const SizedBox(width: 4),
                        Text(
                          'Message sous modération',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],

                  // Contenu du message
                  Text(
                    msg.text,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w400,
                      color: isMe ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 5),

            // Timbre horaire et état d'envoi Lottie
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  msg.timestamp,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  LottieSendingStatus(isSending: msg.isSending),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construit une bulle visuelle distinctive pour les messages d'avertissement du système anti-fraude.
  /// 
  /// @param msg Message système contenant le texte de sécurité.
  /// @return Widget La carte d'avertissement modération avec icône de bouclier.
  Widget _buildSystemWarningBubble(ChatMessage msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFCA5A5)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0DF87171),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: Color(0xFFDC2626),
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modération & Sécurité Anti-Fraude',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF991B1B),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      msg.text,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFF7F1D1D),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit la barre de saisie inférieure ultra-ergonomique (style Figma / Engineering UI).
  /// 
  /// @return Widget La zone d'interaction inférieure avec champ texte, boutons d'action et bouton d'envoi.
  Widget _buildInputBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
        ),
        child: Row(
          children: [
            // Bouton pièce jointe / document
            Tooltip(
              message: 'Joindre un fichier',
              child: InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Pièces jointes disponibles sous peu !',
                        style: GoogleFonts.poppins(),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.attach_file_rounded,
                    color: Color(0xFF64748B),
                    size: 20,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            // Bouton note vocale / microphone
            Tooltip(
              message: 'Enregistrer une note vocale',
              child: InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Enregistrement de note vocale disponible bientôt !',
                        style: GoogleFonts.poppins(),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mic_none_rounded,
                    color: Color(0xFF64748B),
                    size: 20,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Champ de saisie texte principal avec bordure active dynamique
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _canSend ? _accentColor.withOpacity(0.5) : const Color(0xFFCBD5E1),
                    width: _canSend ? 1.5 : 1.0,
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  onSubmitted: (_) => _handleSend(),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Rédiger un message...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13.5,
                      color: const Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Bouton d'envoi interactif (Style Figma)
            LottieSendButton(
              color: _accentColor,
              enabled: _canSend,
              onTap: _handleSend,
            ),
          ],
        ),
      ),
    );
  }
}
