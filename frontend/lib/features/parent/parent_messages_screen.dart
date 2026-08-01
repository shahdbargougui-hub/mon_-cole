import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';

/// Écran D8 : Messagerie Parent (ParentMessagesScreen).
/// Espace de discussion sécurisé entre le parent et les enseignants de l'enfant.
class ParentMessagesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  /// Nom de l'enseignant pré-sélectionné à l'ouverture (optionnel)
  final String? initialTeacher;

  /// Crée une instance de [ParentMessagesScreen].
  const ParentMessagesScreen({
    super.key,
    this.onBack,
    this.initialTeacher,
  });

  @override
  State<ParentMessagesScreen> createState() => _ParentMessagesScreenState();
}

class _ParentMessagesScreenState extends State<ParentMessagesScreen> {
  String? _openThread;
  final TextEditingController _msgController = TextEditingController();

  final List<Map<String, String>> _conversations = [
    {
      'teacher': 'Mme. Salma Ben Ali',
      'subject': 'Mathématiques',
      'lastMsg': 'Merci pour votre message, Youssef progresse bien !',
      'time': 'Aujourd\'hui',
      'unread': '0',
    },
    {
      'teacher': 'M. Hedi Kallel',
      'subject': 'Langue Arabe',
      'lastMsg': 'Pouvez-vous vous assurer qu\'il révise le chapitre 4 ?',
      'time': 'Hier',
      'unread': '1',
    },
  ];

  final List<Map<String, String>> _thread = [
    {'sender': 'teacher', 'text': 'Bonjour, Youssef a bien participé aujourd\'hui.', 'time': '09:15'},
    {'sender': 'parent', 'text': 'Merci professeur, je suis soulagé(e) d\'apprendre ça !', 'time': '10:30'},
    {'sender': 'teacher', 'text': 'Merci pour votre message, Youssef progresse bien !', 'time': '10:45'},
  ];

  /// Envoie un message dans le fil de discussion ouvert.
  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _thread.add({'sender': 'parent', 'text': text, 'time': 'Maintenant'});
      _msgController.clear();
    });
  }

  @override
  void initState() {
    super.initState();
    // Ouvre automatiquement le thread si un enseignant est passé en paramètre
    if (widget.initialTeacher != null) {
      _openThread = widget.initialTeacher;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: (widget.onBack != null || _openThread != null)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.brandPrimaryDark),
                onPressed: () {
                  if (_openThread != null) {
                    setState(() => _openThread = null);
                  } else {
                    widget.onBack?.call();
                  }
                },
              )
            : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_openThread ?? 'Messagerie', style: AppTextStyles.h2),
            const SizedBox(width: 6),
            // Bouclier de modération IA
            const Tooltip(
              message: 'Modération IA Anti-Fraude Active',
              child: Icon(Icons.shield_outlined,
                  color: AppColors.brandPrimary, size: 20),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: _openThread == null
              ? _buildConversationList()
              : _buildThreadView(),
        ),
      ),
    );
  }

  /// Vue de la liste des conversations
  Widget _buildConversationList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _conversations.length,
      itemBuilder: (context, index) {
        final conv = _conversations[index];
        final hasUnread = conv['unread'] != '0';

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CustomCard(
            onTap: () => setState(() => _openThread = conv['teacher']),
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor:
                          AppColors.brandPrimary.withOpacity(0.15),
                      child: Text(
                        conv['teacher']![0],
                        style: AppTextStyles.h2
                            .copyWith(color: AppColors.brandPrimary),
                      ),
                    ),
                    if (hasUnread)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: AppColors.statusError,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              conv['unread']!,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            conv['teacher']!,
                            style: AppTextStyles.bodyMedium
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(conv['time']!,
                              style: AppTextStyles.caption
                                  .copyWith(fontSize: 11)),
                        ],
                      ),
                      Text(
                        conv['subject']!,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.roleTeacher),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        conv['lastMsg']!,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          color: hasUnread
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight: hasUnread
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Vue du fil de discussion
  Widget _buildThreadView() {
    return Column(
      children: [
        // Bannière de modération IA
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppColors.brandPrimary.withOpacity(0.08),
          child: Row(
            children: [
              const Icon(Icons.security_rounded,
                  size: 14, color: AppColors.brandPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Discussion protégée par la modération IA anti-fraude.',
                  style: AppTextStyles.caption.copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
        ),

        // Messages
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _thread.length,
            itemBuilder: (context, index) {
              final msg = _thread[index];
              final isParent = msg['sender'] == 'parent';

              return Align(
                alignment: isParent
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isParent
                        ? AppColors.brandPrimary
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [if (!isParent) AppColors.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: isParent
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        msg['text']!,
                        style: AppTextStyles.body.copyWith(
                          color: isParent
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        msg['time']!,
                        style: TextStyle(
                          fontSize: 10,
                          color: isParent
                              ? Colors.white60
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Champ de saisie
        Container(
          color: Colors.white,
          padding: EdgeInsets.only(
            left: 16,
            right: 8,
            top: 10,
            bottom: MediaQuery.of(context).viewInsets.bottom + 10,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgController,
                  decoration: const InputDecoration(
                    hintText: 'Rédiger un message...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _sendMessage,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    gradient: AppColors.accentCtaGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
