import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/kids_icon.dart';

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

/// Écran A9 : Inscription Dossier avec Lottie Loading.json animation & Kids design.
class DocumentUploadScreen extends StatefulWidget {
  final VoidCallback onCompleted;
  final VoidCallback onBack;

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

  void _pickAndUploadDocument(DocumentItem doc) {
    setState(() {
      doc.status = 'envoye';
      doc.progress = 1.0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Document "${doc.title}" téléversé avec succès ! 🎉')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: widget.onBack,
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: KidsIcon(
              icon: Icons.arrow_back_ios_new_rounded,
              size: 40,
              iconSize: 18,
              colorTheme: KidsIconTheme.purple,
              isBubble: true,
            ),
          ),
        ),
        title: Text('Dossier d\'Inscription 📄', style: AppTextStyles.h2),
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
                    /// Header Lottie Animation Loading.json
                    Center(
                      child: SizedBox(
                        height: 100,
                        child: Lottie.asset(
                          'assets/lottie/Loading.json',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'Pièces Justificatives 📁✨',
                      style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Téléversez les documents requis pour finaliser l\'inscription scolaire.',
                      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),

                    ..._documents.map((doc) => _buildDocumentCard(doc)),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(24),
                child: PrimaryButton(
                  label: 'Soumettre mon dossier 🚀',
                  onPressed: widget.onCompleted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppColors.cardShadow],
        border: Border.all(color: const Color(0xFFE7E3F7), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const KidsIcon(
                icon: Icons.file_present_rounded,
                size: 44,
                iconSize: 22,
                colorTheme: KidsIconTheme.purple,
                isBubble: true,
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
              KidsIcon(
                icon: Icons.camera_alt_rounded,
                size: 40,
                iconSize: 18,
                colorTheme: KidsIconTheme.teal,
                isBubble: true,
                onTap: () => _pickAndUploadDocument(doc),
              ),
              const SizedBox(width: 8),
              KidsIcon(
                icon: Icons.upload_file_rounded,
                size: 40,
                iconSize: 18,
                colorTheme: KidsIconTheme.blue,
                isBubble: true,
                onTap: () => _pickAndUploadDocument(doc),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
