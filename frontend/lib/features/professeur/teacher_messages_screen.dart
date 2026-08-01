import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';

/// Écran C9 : Messagerie Enseignant (ProfMessagesScreen / Chat parents).
/// Permet la communication en temps réel avec les parents d'élèves avec modération IA intégrée.
class TeacherMessagesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherMessagesScreen({super.key, this.onBack});

  @override
  State<TeacherMessagesScreen> createState() => _TeacherMessagesScreenState();
}

class _TeacherMessagesScreenState extends State<TeacherMessagesScreen> {
  String? _selectedConversation;

  final List<Map<String, String>> _conversations = [
    {
      'parent': 'Mme. Amina Ben Ammar',
      'child': 'Youssef (5ème A)',
      'lastMsg': 'Bonjour professeur, Youssef sera absent demain pour rendez-vous médical.',
      'time': '10:14',
      'unread': '1',
    },
    {
      'parent': 'M. Karim Triki',
      'child': 'Amina (5ème A)',
      'lastMsg': 'Merci pour les explications sur le devoir de mathématiques !',
      'time': 'Hier',
      'unread': '0',
    },
  ];

  final List<Map<String, String>> _threadMessages = [
    {'sender': 'parent', 'text': 'Bonjour professeur, Youssef sera absent demain pour rendez-vous médical.', 'time': '10:14'},
    {'sender': 'prof', 'text': 'Bonjour Mme. Ben Ammar, c\'est bien noté. Merci de m\'avoir prévenu !', 'time': '10:20'},
  ];

  final TextEditingController _msgInputController = TextEditingController();

  void _sendMessage() {
    if (_msgInputController.text.trim().isEmpty) return;
    setState(() {
      _threadMessages.add({
        'sender': 'prof',
        'text': _msgInputController.text.trim(),
        'time': 'Maintenant',
      });
      _msgInputController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.onBack != null || _selectedConversation != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
                onPressed: () {
                  if (_selectedConversation != null) {
                    setState(() => _selectedConversation = null);
                  } else if (widget.onBack != null) {
                    widget.onBack!();
                  }
                },
              )
            : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_selectedConversation ?? 'Messagerie Parents', style: AppTextStyles.h2),
            const SizedBox(width: 6),
            const Icon(Icons.shield_outlined, color: AppColors.brandPrimary, size: 20), // Bouclier Modération IA
          ],
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: _selectedConversation == null ? _buildConversationList() : _buildThreadView(),
        ),
      ),
    );
  }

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
            onTap: () => setState(() => _selectedConversation = conv['parent']),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
                  child: Text(conv['parent']![3], style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(conv['parent']!, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                          Text(conv['time']!, style: AppTextStyles.caption.copyWith(fontSize: 11)),
                        ],
                      ),
                      Text('Élève : ${conv['child']}', style: AppTextStyles.caption.copyWith(color: AppColors.roleTeacher)),
                      const SizedBox(height: 4),
                      Text(
                        conv['lastMsg']!,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          color: hasUnread ? AppColors.textPrimary : AppColors.textSecondary,
                          fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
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

  Widget _buildThreadView() {
    return Column(
      children: [
        /// Bannière inline de modération IA
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppColors.brandPrimary.withOpacity(0.1),
          child: Row(
            children: [
              const Icon(Icons.security_rounded, size: 16, color: AppColors.brandPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Cette discussion est protégée par la modération IA anti-fraude.',
                  style: AppTextStyles.caption.copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _threadMessages.length,
            itemBuilder: (context, index) {
              final msg = _threadMessages[index];
              final isProf = msg['sender'] == 'prof';

              return Align(
                alignment: isProf ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isProf ? AppColors.roleTeacher : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [if (!isProf) AppColors.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: isProf ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(
                        msg['text']!,
                        style: AppTextStyles.body.copyWith(color: isProf ? Colors.white : AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        msg['time']!,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          color: isProf ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        /// Zone de saisie
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgInputController,
                  decoration: const InputDecoration(
                    hintText: 'Rédiger un message...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send_rounded, color: AppColors.roleTeacher),
                onPressed: _sendMessage,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
