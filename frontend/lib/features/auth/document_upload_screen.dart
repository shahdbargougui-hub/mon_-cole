import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Modèle représentant un document requis pour le dossier d'inscription complet.
class DetailedDocumentItem {
  final String id;
  final String category;
  final String title;
  final String subtitle;
  final bool isMandatory;
  String status; // 'manquant', 'envoye', 'valide'

  DetailedDocumentItem({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    this.isMandatory = true,
    this.status = 'manquant',
  });
}

/// Écran d'inscription - Téléversement complet des pièces du dossier d'inscription de l'enfant.
/// Conforme aux spécifications avec classement par sections (Élève, Parents, Médical, Scolaire, Règlement).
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
  /// Liste officielle complète des pièces requises au dossier d'inscription.
  final List<DetailedDocumentItem> _documentsList = [
    // ── Concernant l'élève ───────────────────────────────────────────────
    DetailedDocumentItem(
      id: '1',
      category: 'Élève',
      title: 'Extrait de naissance (moins de 3 mois)',
      subtitle: 'Copie intégrale avec QR code ou tampon officiel',
      status: 'valide',
    ),
    DetailedDocumentItem(
      id: '2',
      category: 'Élève',
      title: '2 à 4 photos d\'identité récentes',
      subtitle: 'Fond blanc clair, nom et prénom inscrits au dos',
      status: 'envoye',
    ),
    DetailedDocumentItem(
      id: '3',
      category: 'Élève',
      title: 'Copie du passeport (élèves de nationalité étrangère)',
      subtitle: 'Uniquement pour les élèves de nationalité étrangère',
      isMandatory: false,
      status: 'manquant',
    ),

    // ── Concernant les parents / tuteurs ──────────────────────────────
    DetailedDocumentItem(
      id: '4',
      category: 'Parents / Tuteurs',
      title: 'Copie de la CIN du père et de la mère (ou tuteur)',
      subtitle: 'Recto-verso lisible des cartes d\'identité des deux parents',
      status: 'valide',
    ),
    DetailedDocumentItem(
      id: '5',
      category: 'Parents / Tuteurs',
      title: 'Formulaire d\'inscription rempli et signé',
      subtitle: 'Document officiel téléchargeable ou numérisé',
      status: 'manquant',
    ),
    DetailedDocumentItem(
      id: '6',
      category: 'Parents / Tuteurs',
      title: 'Engagement financier et règlement intérieur signés',
      subtitle: 'Mention manuscrite « Lu et approuvé » requise',
      status: 'manquant',
    ),

    // ── Dossier médical ──────────────────────────────────────────────────
    DetailedDocumentItem(
      id: '7',
      category: 'Dossier Médical',
      title: 'Copie de la page des vaccins à jour (carnet de santé)',
      subtitle: 'Carnet de santé avec vaccins obligatoires certifiés',
      status: 'valide',
    ),
    DetailedDocumentItem(
      id: '8',
      category: 'Dossier Médical',
      title: 'Certificat médical d\'aptitude & non-contagion',
      subtitle: 'Attestation d\'absence de maladie contagieuse et aptitude physique',
      status: 'manquant',
    ),

    // ── Dossier scolaire (transfert ou réorientation) ───────────────────
    DetailedDocumentItem(
      id: '9',
      category: 'Dossier Scolaire',
      title: 'Certificat de scolarité / présence de l\'ancien établissement',
      subtitle: 'Justificatif de fréquentation de l\'année précédente',
      status: 'manquant',
    ),
    DetailedDocumentItem(
      id: '10',
      category: 'Dossier Scolaire',
      title: 'Certificat de radiation (Exeat) en cas de transfert',
      subtitle: 'Obligatoire pour les transferts d\'établissement',
      isMandatory: false,
      status: 'manquant',
    ),
    DetailedDocumentItem(
      id: '11',
      category: 'Dossier Scolaire',
      title: 'Bulletins de notes / livret scolaire des périodes précédentes',
      subtitle: 'Relevés de notes officiels des 3 trimestres précédents',
      status: 'manquant',
    ),

    // ── Règlement des frais ─────────────────────────────────────────────
    DetailedDocumentItem(
      id: '12',
      category: 'Règlement des Frais',
      title: 'Reçu d\'acquittement des frais d\'inscription',
      subtitle: 'Preuve de paiement de la première tranche ou frais de dossier',
      status: 'envoye',
    ),
  ];

  /// Simule la sélection d'un fichier et son téléversement immédiat.
  /// 
  /// @param doc Le document à mettre à jour.
  /// @return void
  /// @sideEffects Met à jour le statut du document vers 'envoye'.
  void _uploadDocument(DetailedDocumentItem doc) {
    setState(() {
      doc.status = 'envoye';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Document "${doc.title}" téléversé avec succès ! 🚀'),
        backgroundColor: AppColors.brandPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calcul du nombre de documents requis déjà fournis
    final uploadedCount = _documentsList
        .where((d) => d.status == 'envoye' || d.status == 'valide')
        .length;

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
        title: Text('Dossier d\'Inscription 🎒', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.getBackgroundGradient(context),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Header Lottie Animation
                    Center(
                      child: SizedBox(
                        height: 90,
                        child: AppNetworkLottie(
                          url: AppLottieRegistry.documentUpload,
                          height: 90,
                          width: 90,
                          fallbackIcon: Icons.upload_file_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      'Pièces du Dossier d\'Inscription 📁',
                      style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Progression : $uploadedCount / ${_documentsList.length} pièces téléversées',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.brandPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),

                    // Liste de toutes les catégories de documents
                    _buildCategorySection('Élève 👧', 'Élève'),
                    _buildCategorySection('Parents & Tuteurs 👨‍👩‍👧', 'Parents / Tuteurs'),
                    _buildCategorySection('Dossier Médical 🩺', 'Dossier Médical'),
                    _buildCategorySection('Dossier Scolaire 📚', 'Dossier Scolaire'),
                    _buildCategorySection('Règlement des Frais 💳', 'Règlement des Frais'),
                  ],
                ),
              ),

              // Bouton fixe de soumission finale du dossier
              Padding(
                padding: const EdgeInsets.all(20),
                child: PrimaryButton(
                  label: 'Valider et Soumettre le Dossier 🚀',
                  onPressed: widget.onCompleted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit un groupe de cartes pour une catégorie spécifique.
  /// 
  /// @param categoryTitle Le nom affiché de la catégorie avec émoji.
  /// @param categoryKey Le filtre interne de catégorie.
  /// @return Widget Le bloc de cartes.
  Widget _buildCategorySection(String categoryTitle, String categoryKey) {
    final docs = _documentsList.where((d) => d.category == categoryKey).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Text(
            categoryTitle,
            style: AppTextStyles.h3.copyWith(color: AppColors.brandPrimaryDark),
          ),
        ),
        ...docs.map((doc) => _buildDocumentCard(doc)),
      ],
    );
  }

  /// Construit la carte individuelle d'un document requis avec son bouton dédié de téléversement.
  /// 
  /// @param doc Le document à afficher.
  /// @return Widget La carte visuelle avec badge de statut.
  Widget _buildDocumentCard(DetailedDocumentItem doc) {
    StatusBadgeType badgeType;
    String badgeLabel;

    switch (doc.status) {
      case 'valide':
        badgeType = StatusBadgeType.success;
        badgeLabel = 'Validé ✓';
        break;
      case 'envoye':
        badgeType = StatusBadgeType.info;
        badgeLabel = 'Téléversé ⏳';
        break;
      case 'manquant':
      default:
        badgeType = doc.isMandatory ? StatusBadgeType.warning : StatusBadgeType.info;
        badgeLabel = doc.isMandatory ? 'Requis !' : 'Optionnel';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [AppColors.cardShadow],
        border: Border.all(
          color: doc.status == 'valide'
              ? const Color(0xFF2ECC71)
              : const Color(0xFFE7E3F7),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const KidsIcon(
                icon: Icons.upload_file_rounded,
                size: 38,
                iconSize: 20,
                colorTheme: KidsIconTheme.purple,
                isBubble: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.title,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      doc.subtitle,
                      style: AppTextStyles.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              StatusBadge(label: badgeLabel, type: badgeType),
            ],
          ),
          const SizedBox(height: 12),

          // Bouton dédié de téléversement
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _uploadDocument(doc),
                style: ElevatedButton.styleFrom(
                  backgroundColor: doc.status == 'valide'
                      ? const Color(0xFF2ECC71)
                      : AppColors.brandPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                icon: const Icon(Icons.cloud_upload_rounded,
                    size: 16, color: Colors.white),
                label: Text(
                  doc.status == 'valide'
                      ? 'Remplacer le document'
                      : 'Téléverser (Upload)',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
