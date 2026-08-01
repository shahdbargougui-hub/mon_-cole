import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Pièce justificative du dossier d'inscription.
class _DocumentRow extends StatelessWidget {
  final String label;
  final bool isUploaded;
  final VoidCallback? onUpload;

  const _DocumentRow({
    required this.label,
    required this.isUploaded,
    this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(
            isUploaded ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: isUploaded ? AppColors.statusSuccess : AppColors.textSecondary,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isUploaded
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                )),
          ),
          GestureDetector(
            onTap: onUpload,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isUploaded
                    ? AppColors.statusSuccess.withOpacity(0.1)
                    : AppColors.brandPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isUploaded ? 'Téléchargé ✓' : 'Uploader',
                style: AppTextStyles.caption.copyWith(
                  color: isUploaded
                      ? AppColors.statusSuccess
                      : AppColors.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Écran D11 : Dossier d'Inscription (ParentInscriptionScreen).
/// Suivi complet du dossier d'inscription scolaire de l'enfant :
/// état global, pièces justificatives à fournir, et actions de soumission.
class ParentInscriptionScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ParentInscriptionScreen({super.key, this.onBack});

  @override
  State<ParentInscriptionScreen> createState() =>
      _ParentInscriptionScreenState();
}

class _ParentInscriptionScreenState extends State<ParentInscriptionScreen> {
  // Statut global du dossier : 'en_attente', 'incomplet', 'valide'
  final String _dossierStatus = 'incomplet';

  // Suivi de chaque pièce justificative
  final Map<String, bool> _documents = {
    'Acte de Naissance': true,
    'Photo d\'Identité': true,
    'Fiche Sanitaire': false,
    'Bulletin de l\'Année Précédente': false,
    'Justificatif de Domicile': true,
  };

  /// Calcule le nombre de pièces déjà soumises.
  int get _uploadedCount =>
      _documents.values.where((v) => v).length;

  /// Calcule le pourcentage de complétude du dossier.
  double get _completionRate =>
      _uploadedCount / _documents.length;

  /// Simule le dépôt d'un document.
  void _simulateUpload(String docName) {
    setState(() => _documents[docName] = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Document « $docName » chargé avec succès !'),
        backgroundColor: AppColors.statusSuccess,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusConfig = _buildStatusConfig();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.brandPrimaryDark),
                onPressed: widget.onBack,
              )
            : null,
        title: Text('Dossier d\'Inscription', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration:
            const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Statut global avec progression
              CustomCard(
                accentColor: statusConfig['color'] as Color,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Dossier de Youssef Ben Ammar',
                                  style: AppTextStyles.h3),
                              const SizedBox(height: 4),
                              Text('Classe : 5ème A • Année 2026-2027',
                                  style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        StatusBadge(
                          label: statusConfig['label'] as String,
                          customColor: statusConfig['color'] as Color,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Barre de progression du dossier
                    Row(
                      children: [
                        Text(
                          '$_uploadedCount / ${_documents.length} documents',
                          style: AppTextStyles.caption
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Text(
                          '${(_completionRate * 100).toInt()}%',
                          style: AppTextStyles.caption.copyWith(
                              color: statusConfig['color'] as Color,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _completionRate,
                        minHeight: 8,
                        backgroundColor: AppColors.inputFill,
                        color: statusConfig['color'] as Color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Section Pièces Justificatives
              Text('Pièces Justificatives 📄',
                  style: AppTextStyles.sectionTitle),
              const SizedBox(height: 12),
              CustomCard(
                child: Column(
                  children: _documents.entries.map((entry) {
                    return Column(
                      children: [
                        _DocumentRow(
                          label: entry.key,
                          isUploaded: entry.value,
                          onUpload: entry.value
                              ? null
                              : () => _simulateUpload(entry.key),
                        ),
                        if (entry.key != _documents.keys.last)
                          const Divider(
                              height: 1, color: AppColors.inputFill),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Section Paiement Scolarité
              Text('Paiement de Scolarité 💳',
                  style: AppTextStyles.sectionTitle),
              const SizedBox(height: 12),
              CustomCard(
                accentColor: AppColors.statusSuccess,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.statusSuccess.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.payments_outlined,
                          color: AppColors.statusSuccess, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Frais de Scolarité T1',
                              style: AppTextStyles.bodyMedium
                                  .copyWith(fontWeight: FontWeight.bold)),
                          Text('Échéance : 01 Nov 2026',
                              style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    const StatusBadge(
                      label: 'Payé',
                      type: StatusBadgeType.success,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CustomCard(
                accentColor: AppColors.statusWarning,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.statusWarning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.payments_outlined,
                          color: AppColors.statusWarning, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Frais de Scolarité T2',
                              style: AppTextStyles.bodyMedium
                                  .copyWith(fontWeight: FontWeight.bold)),
                          Text('Échéance : 01 Feb 2027',
                              style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    const StatusBadge(
                      label: 'En attente',
                      type: StatusBadgeType.warning,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Bouton de soumission finale
              AnimatedOpacity(
                opacity: _completionRate == 1.0 ? 1.0 : 0.5,
                duration: const Duration(milliseconds: 300),
                child: ElevatedButton.icon(
                  onPressed: _completionRate == 1.0
                      ? () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Dossier soumis avec succès ! 🎉'),
                              backgroundColor: AppColors.statusSuccess,
                            ),
                          )
                      : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 54),
                    backgroundColor: AppColors.statusSuccess,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                  label: Text(
                    'Soumettre le Dossier Complet',
                    style: AppTextStyles.button,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Retourne la couleur et le libellé correspondant à l'état du dossier.
  Map<String, dynamic> _buildStatusConfig() {
    switch (_dossierStatus) {
      case 'valide':
        return {'color': AppColors.statusSuccess, 'label': 'Validé ✓'};
      case 'incomplet':
        return {'color': AppColors.statusWarning, 'label': 'Incomplet'};
      case 'en_attente':
      default:
        return {'color': AppColors.textSecondary, 'label': 'En attente'};
    }
  }
}
