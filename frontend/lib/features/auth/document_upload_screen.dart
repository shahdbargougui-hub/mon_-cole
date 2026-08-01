import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/status_badge.dart';

/// Document requis pour le dossier d'inscription.
class DocumentItem {
  final String id;
  final String category;
  final String title;
  final String subtitle;
  String status; // 'manquant', 'envoye', 'valide', 'rejete'
  double progress;

  DocumentItem({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    this.status = 'manquant',
    this.progress = 0.0,
  });
}

/// Écran A9 : Inscription Dossier & Téléversement de Documents.
/// Gère la soumission des pièces justificatives catégorisées avec suivi d'état (Manquant, Envoyé, Validé).
class DocumentUploadScreen extends StatefulWidget {
  /// Callback appelé quand tous les documents sont téléversés et validés
  final VoidCallback onCompleted;

  /// Callback retour
  final VoidCallback onBack;

  /// Crée une instance de [DocumentUploadScreen].
  const DocumentUploadScreen({
    super.key,
    required this.onCompleted,
    required this.onBack,
  });

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  final List<DocumentItem> _documents = [
    DocumentItem(
      id: '1',
      category: 'Élève',
      title: 'Extrait de Naissance',
      subtitle: 'Format PDF ou Photo lisible',
      status: 'valide',
      progress: 1.0,
    ),
    DocumentItem(
      id: '2',
      category: 'Parents',
      title: 'Copie Carte d\'Identité (CIN)',
      subtitle: 'Recto-verso du responsable légal',
      status: 'envoye',
      progress: 1.0,
    ),
    DocumentItem(
      id: '3',
      category: 'Médical',
      title: 'Carnet de Santé & Vaccins',
      subtitle: 'Page des vaccins obligatoires',
      status: 'manquant',
      progress: 0.0,
    ),
    DocumentItem(
      id: '4',
      category: 'Scolaire',
      title: 'Dernier Bulletin Scolaire',
      subtitle: 'Bulletins de l\'année précédente',
      status: 'manquant',
      progress: 0.0,
    ),
  ];

  /// Simule le téléversement d'un fichier sélectionné.
  void _pickAndUploadDocument(DocumentItem doc) {
    setState(() {
      doc.status = 'envoye';
      doc.progress = 1.0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Document "${doc.title}" téléversé avec succès !')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
          onPressed: widget.onBack,
        ),
        title: Text('Dossier d\'Inscription', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      'Pièces Justificatives 📁',
                      style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Téléversez les documents requis pour finaliser l\'inscription scolaire.',
                      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),

                    /// Cartes de documents
                    ..._documents.map((doc) => _buildDocumentCard(doc)),
                  ],
                ),
              ),

              /// Pied de page avec bouton d'action
              Padding(
                padding: const EdgeInsets.all(24),
                child: PrimaryButton(
                  label: 'Soumettre mon dossier',
                  onPressed: widget.onCompleted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit la carte d'un document spécifique
  Widget _buildDocumentCard(DocumentItem doc) {
    StatusBadgeType badgeType;
    String badgeLabel;

    switch (doc.status) {
      case 'valide':
        badgeType = StatusBadgeType.success;
        badgeLabel = 'Validé ✓';
        break;
      case 'envoye':
        badgeType = StatusBadgeType.info;
        badgeLabel = 'En examen ⏳';
        break;
      case 'rejete':
        badgeType = StatusBadgeType.error;
        badgeLabel = 'À corriger ✕';
        break;
      case 'manquant':
      default:
        badgeType = StatusBadgeType.warning;
        badgeLabel = 'Manquant !';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.file_present_rounded, color: AppColors.brandPrimary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.title,
                      style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Catégorie: ${doc.category}',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              StatusBadge(label: badgeLabel, type: badgeType),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  doc.subtitle,
                  style: AppTextStyles.caption,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.camera_alt_rounded, color: AppColors.brandPrimary),
                onPressed: () => _pickAndUploadDocument(doc),
              ),
              IconButton(
                icon: const Icon(Icons.upload_file_rounded, color: AppColors.brandPrimary),
                onPressed: () => _pickAndUploadDocument(doc),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
