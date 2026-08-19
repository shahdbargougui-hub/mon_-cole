import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/chat_models.dart';
import '../../../shared/widgets/lottie_chat_widgets.dart';

/// Composant du volet gauche (ChatListScreen) affichant l'en-tête "Messages",
/// la barre de recherche et la liste filtrable des conversations.
class ChatListScreen extends StatefulWidget {
  final List<ChatConversation> conversations;
  final String? selectedConversationId;
  final ValueChanged<ChatConversation> onSelectConversation;
  final ChatRole role;
  final VoidCallback? onNewChat;

  /// Constructeur de [ChatListScreen].
  /// 
  /// @param conversations Liste des conversations actives.
  /// @param selectedConversationId Identifiant de la conversation sélectionnée.
  /// @param onSelectConversation Callback lors de la sélection d'une conversation.
  /// @param role Rôle utilisateur déterminant la couleur d'accentuation (Professeur / Parent).
  /// @param onNewChat Callback pour ouvrir une nouvelle discussion.
  const ChatListScreen({
    super.key,
    required this.conversations,
    required this.selectedConversationId,
    required this.onSelectConversation,
    required this.role,
    this.onNewChat,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  /// Retourne la couleur d'accentuation dynamique selon le rôle de l'utilisateur.
  /// 
  /// @return Color Violet pour Enseignant, Indigo pour Parent.
  Color get _accentColor {
    return widget.role == ChatRole.professeur
        ? const Color(0xFF7C4DFF) // Violet Professeur
        : const Color(0xFF3F51B5); // Indigo Parent
  }

  /// Filtre la liste des conversations selon la saisie dans la barre de recherche.
  /// 
  /// @return List<ChatConversation> La liste filtrée.
  List<ChatConversation> _getFilteredConversations() {
    if (_searchQuery.trim().isEmpty) {
      return widget.conversations;
    }
    final q = _searchQuery.toLowerCase();
    return widget.conversations.where((c) {
      return c.contactName.toLowerCase().contains(q) ||
          c.subtitle.toLowerCase().contains(q) ||
          c.lastMessage.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _getFilteredConversations();

    return Container(
      color: const Color(0xFFE0F7FA),
      child: Column(
        children: [
          // ── En-tête de la liste ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Messages',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                if (widget.onNewChat != null)
                  IconButton(
                    onPressed: widget.onNewChat,
                    icon: Icon(Icons.edit_note_rounded, color: _accentColor, size: 28),
                    tooltip: 'Nouvelle conversation',
                  ),
              ],
            ),
          ),

          // ── Champ de recherche ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFB2EBF2)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF1E293B)),
                decoration: InputDecoration(
                  hintText: 'Rechercher un parent ou enseignant...',
                  hintStyle: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF94A3B8)),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF94A3B8)),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // ── Liste des conversations ou état vide Lottie ─────────────────────
          Expanded(
            child: filteredList.isEmpty
                ? LottieEmptyState(
                    title: 'Aucune discussion',
                    message: _searchQuery.isNotEmpty
                        ? 'Aucun contact ne correspond à "$_searchQuery".'
                        : 'Vos échanges récents avec l\'école apparaîtront ici.',
                  )
                : ListView.separated(
                    itemCount: filteredList.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      indent: 74,
                      endIndent: 20,
                      color: Color(0xFFF1F5F9),
                    ),
                    itemBuilder: (context, index) {
                      final conv = filteredList[index];
                      final isSelected = conv.id == widget.selectedConversationId;

                      return _buildConversationTile(conv, isSelected);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// Construit un élément de liste représentant une conversation.
  /// 
  /// @param conv L'objet conversation à afficher.
  /// @param isSelected Indique si cet élément est actuellement actif.
  /// @return Widget La tuile de conversation stylisée avec surbrillance d'accentuation.
  Widget _buildConversationTile(ChatConversation conv, bool isSelected) {
    return InkWell(
      onTap: () => widget.onSelectConversation(conv),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? _accentColor.withOpacity(0.12) : Colors.transparent,
          border: isSelected
              ? Border(
                  left: BorderSide(color: _accentColor, width: 4),
                )
              : null,
        ),
        child: Row(
          children: [
            // ── Avatar avec indicateur en ligne ─────────────────────────────
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: _accentColor.withOpacity(0.15),
                  child: Text(
                    conv.contactName.isNotEmpty ? conv.contactName[0] : '?',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _accentColor,
                    ),
                  ),
                ),
                if (conv.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 14),

            // ── Informations du contact & Aperçu du message ──────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          conv.contactName,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: isSelected || conv.unreadCount > 0
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: const Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        conv.timeLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: conv.unreadCount > 0 ? FontWeight.w600 : FontWeight.w400,
                          color: conv.unreadCount > 0 ? _accentColor : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    conv.subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: _accentColor.withOpacity(0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (conv.hasMicIcon) ...[
                        Icon(Icons.mic_rounded, size: 14, color: _accentColor),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          conv.lastMessage,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: conv.unreadCount > 0
                                ? const Color(0xFF1E293B)
                                : const Color(0xFF64748B),
                            fontWeight: conv.unreadCount > 0
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (conv.unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: _accentColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${conv.unreadCount}',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
