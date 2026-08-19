/// Énumération des rôles d'utilisateurs pour personnaliser la couleur d'accentuation.
enum ChatRole {
  professeur,
  parent,
}

/// Modèle représentant un message dans un fil de discussion.
class ChatMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final String timestamp;
  final String? dateLabel;
  final bool isSentByMe;
  final bool isSending;
  final bool isFlagged;
  final bool isSystemWarning;
  final bool hasMicIcon;

  /// Crée une instance de [ChatMessage].
  /// 
  /// @param id Identifiant unique du message.
  /// @param conversationId Identifiant de la conversation parent.
  /// @param senderId Identifiant de l'expéditeur.
  /// @param text Contenu textuel du message.
  /// @param timestamp Heure d'envoi du message (ex: "10:14").
  /// @param dateLabel Libellé du séparateur de jour optionnel (ex: "Aujourd'hui").
  /// @param isSentByMe Vrai si le message a été envoyé par l'utilisateur courant.
  /// @param isSending Vrai si le message est en cours d'envoi (animation spinner).
  /// @param isFlagged Vrai si le message est signalé par le système de modération (bordure rouge).
  /// @param isSystemWarning Vrai si c'est un message d'avertissement système anti-fraude.
  /// @param hasMicIcon Vrai si une note vocale est rattachée.
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.dateLabel,
    required this.isSentByMe,
    this.isSending = false,
    this.isFlagged = false,
    this.isSystemWarning = false,
    this.hasMicIcon = false,
  });
}

/// Modèle représentant un aperçu de conversation dans la liste de gauche.
class ChatConversation {
  final String id;
  final String contactName;
  final String subtitle;
  final String avatarUrl;
  final String phone;
  final String lastMessage;
  final String timeLabel;
  final int unreadCount;
  final bool hasMicIcon;
  final bool isOnline;

  /// Crée une instance de [ChatConversation].
  /// 
  /// @param id Identifiant unique de la conversation.
  /// @param contactName Nom complet du contact (Parent ou Professeur).
  /// @param subtitle Élève rattaché ou matière enseignée.
  /// @param avatarUrl URL ou lettre initiale pour l'avatar.
  /// @param phone Numéro de téléphone ou identifiant secondaire.
  /// @param lastMessage Extrait du dernier message.
  /// @param timeLabel Heure ou jour du dernier échange.
  /// @param unreadCount Nombre de messages non lus.
  /// @param hasMicIcon Vrai si le dernier message contient une pièce jointe ou note vocale.
  /// @param isOnline Vrai si le contact est actuellement en ligne.
  const ChatConversation({
    required this.id,
    required this.contactName,
    required this.subtitle,
    required this.avatarUrl,
    required this.phone,
    required this.lastMessage,
    required this.timeLabel,
    this.unreadCount = 0,
    this.hasMicIcon = false,
    this.isOnline = false,
  });
}
