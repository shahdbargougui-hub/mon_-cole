import 'package:flutter/material.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Modèle d'un fichier de cours téléchargeable (PDF ou Word).
class CourseFile {
  final String id;
  final String name;
  final String format; // 'pdf' ou 'word'
  final String size;
  final String chapter;
  final String dateAdded;

  const CourseFile({
    required this.id,
    required this.name,
    required this.format,
    required this.size,
    required this.chapter,
    required this.dateAdded,
  });
}

/// Modèle d'un quiz ou exercice rattaché à un chapitre.
class SubjectQuiz {
  final String id;
  final String title;
  final int totalQuestions;
  final int scorePercentage;
  final bool isCompleted;

  const SubjectQuiz({
    required this.id,
    required this.title,
    required this.totalQuestions,
    required this.scorePercentage,
    required this.isCompleted,
  });
}

/// Modèle complet d'une matière officielle du programme primaire tunisien.
class SchoolSubject {
  final String id;
  final String title;
  final String arabicTitle;
  final String imagePath;
  final double completionRate; // Ex: 0.75 pour 75%
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final List<CourseFile> files;
  final List<SubjectQuiz> quizzes;
  final String availability; // 'Tous niveaux' ou 'Dès la 3ème année'

  const SchoolSubject({
    required this.id,
    required this.title,
    required this.arabicTitle,
    required this.imagePath,
    required this.completionRate,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.files,
    required this.quizzes,
    this.availability = 'Tous niveaux',
  });
}

/// Modèle d'un profil d'enfant pour le sélecteur d'espace.
class ChildProfile {
  final String id;
  final String name;
  final String grade;
  final String avatarInitials;
  final Color avatarBgColor;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.grade,
    required this.avatarInitials,
    required this.avatarBgColor,
  });
}

/// Rôle : Écran principal du tableau de bord "Matières & Cours" (ParentCoursesScreen) avec illustrations locales, Lottie animation header et cartes visuelles d'apprentissage.
class ParentCoursesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ParentCoursesScreen({super.key, this.onBack});

  @override
  State<ParentCoursesScreen> createState() => _ParentCoursesScreenState();
}

class _ParentCoursesScreenState extends State<ParentCoursesScreen> {
  // ── Liste des enfants rattachés au parent ─────────────────────────────────
  final List<ChildProfile> _children = const [
    ChildProfile(
      id: '1',
      name: 'Yassine',
      grade: '5ème Année',
      avatarInitials: 'YB',
      avatarBgColor: Color(0xFF6C5CE7),
    ),
    ChildProfile(
      id: '2',
      name: 'Sarah',
      grade: '3ème Année',
      avatarInitials: 'SB',
      avatarBgColor: Color(0xFFFF7A59),
    ),
    ChildProfile(
      id: '3',
      name: 'Mohamed',
      grade: '1ère Année',
      avatarInitials: 'MB',
      avatarBgColor: Color(0xFF2ECC71),
    ),
  ];

  late ChildProfile _activeChild;

  @override
  void initState() {
    super.initState();
    _activeChild = _children.first;
  }

  // ── Données des 9 matières officielles du programme primaire tunisien ────
  List<SchoolSubject> get _subjects {
    return [
      SchoolSubject(
        id: 'ar',
        title: 'Langue Arabe',
        arabicTitle: 'اللغة العربية',
        imagePath: AppLottieRegistry.subjectArabe,
        completionRate: 0.85,
        icon: Icons.menu_book_rounded,
        primaryColor: const Color(0xFF6C5CE7),
        secondaryColor: const Color(0xFFA29BFE),
        availability: 'Tous niveaux',
        files: const [
          CourseFile(
            id: 'ar1',
            name: 'Chapitre 4 : القراءة والقواعد النحوية.pdf',
            format: 'pdf',
            size: '2.4 Mo',
            chapter: 'Grammaire & Lecture',
            dateAdded: '10 Oct 2026',
          ),
          CourseFile(
            id: 'ar2',
            name: 'Exercices d\'Expression Écrite.docx',
            format: 'word',
            size: '1.1 Mo',
            chapter: 'Production Écrite',
            dateAdded: '05 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_ar1', title: 'Quiz Grammaire : الفاعل والمفعول به', totalQuestions: 10, scorePercentage: 90, isCompleted: true),
        ],
      ),
      SchoolSubject(
        id: 'fr',
        title: 'Langue Française',
        arabicTitle: 'اللغة الفرنسية',
        imagePath: AppLottieRegistry.subjectFrench,
        completionRate: 0.65,
        icon: Icons.translate_rounded,
        primaryColor: const Color(0xFF4E9BF5),
        secondaryColor: const Color(0xFF74B9FF),
        availability: 'Dès la 3ème année',
        files: const [
          CourseFile(
            id: 'fr1',
            name: 'Module 3 : La Conjugaison du Présent.pdf',
            format: 'pdf',
            size: '3.1 Mo',
            chapter: 'Grammaire & Verbes',
            dateAdded: '08 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_fr1', title: 'Quiz Conjugaison : Verbes du 1er groupe', totalQuestions: 10, scorePercentage: 65, isCompleted: true),
        ],
      ),
      SchoolSubject(
        id: 'en',
        title: 'Langue Anglaise',
        arabicTitle: 'اللغة الإنكليزية',
        imagePath: AppLottieRegistry.subjectEnglish,
        completionRate: 0.70,
        icon: Icons.language_rounded,
        primaryColor: const Color(0xFFFF5252),
        secondaryColor: const Color(0xFFFF7676),
        availability: 'Dès la 4ème année',
        files: const [
          CourseFile(
            id: 'en1',
            name: 'Unit 2 : Family & Animals Vocabulary.pdf',
            format: 'pdf',
            size: '1.8 Mo',
            chapter: 'Vocabulary & Phonics',
            dateAdded: '12 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_en1', title: 'Quiz Animals & Colours', totalQuestions: 8, scorePercentage: 88, isCompleted: true),
        ],
      ),
      SchoolSubject(
        id: 'math',
        title: 'Mathématiques',
        arabicTitle: 'الرياضيات',
        imagePath: AppLottieRegistry.subjectMath,
        completionRate: 0.80,
        icon: Icons.calculate_rounded,
        primaryColor: const Color(0xFFFF7A59),
        secondaryColor: const Color(0xFFFF9E79),
        availability: 'Tous niveaux',
        files: const [
          CourseFile(
            id: 'm1',
            name: 'Chapitre 3 : Fractions et Nombres Décimaux.pdf',
            format: 'pdf',
            size: '4.2 Mo',
            chapter: 'Arithmétique',
            dateAdded: '11 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_m1', title: 'Quiz Fractions : Addition', totalQuestions: 12, scorePercentage: 85, isCompleted: true),
        ],
      ),
      SchoolSubject(
        id: 'sci',
        title: 'Éveil Scientifique',
        arabicTitle: 'الايقاط العلمي',
        imagePath: AppLottieRegistry.subjectScience,
        completionRate: 0.90,
        icon: Icons.science_rounded,
        primaryColor: const Color(0xFF00B894),
        secondaryColor: const Color(0xFF55EFC4),
        availability: 'Tous niveaux',
        files: const [
          CourseFile(
            id: 'sc1',
            name: 'Chapitre 2 : La Photosynthèse et la Plante.pdf',
            format: 'pdf',
            size: '5.0 Mo',
            chapter: 'Botanique',
            dateAdded: '09 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_sc1', title: 'Quiz Botanique : Chlorophylle', totalQuestions: 10, scorePercentage: 95, isCompleted: true),
        ],
      ),
      SchoolSubject(
        id: 'geo',
        title: 'Histoire & Géographie',
        arabicTitle: 'التاريخ والجغرافيا',
        imagePath: AppLottieRegistry.subjectGeography,
        completionRate: 0.55,
        icon: Icons.public_rounded,
        primaryColor: const Color(0xFFE67E22),
        secondaryColor: const Color(0xFFF39C12),
        availability: 'Dès la 4ème année',
        files: const [
          CourseFile(
            id: 'geo1',
            name: 'Chapitre 1 : Les Reliefs et Climats de Tunisie.pdf',
            format: 'pdf',
            size: '3.4 Mo',
            chapter: 'Géographie Régionale',
            dateAdded: '07 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_g1', title: 'Quiz Carte de Tunisie', totalQuestions: 10, scorePercentage: 70, isCompleted: true),
        ],
      ),
      SchoolSubject(
        id: 'civ',
        title: 'Éducation Civique',
        arabicTitle: 'التربية المدنية',
        imagePath: AppLottieRegistry.subjectCivique,
        completionRate: 0.75,
        icon: Icons.gavel_rounded,
        primaryColor: const Color(0xFF9B59B6),
        secondaryColor: const Color(0xFF8E44AD),
        availability: 'Tous niveaux',
        files: const [
          CourseFile(
            id: 'civ1',
            name: 'Droits et Devoirs de l\'Élève à l\'École.pdf',
            format: 'pdf',
            size: '1.5 Mo',
            chapter: 'Citoyenneté',
            dateAdded: '04 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_c1', title: 'Quiz Règlement de la Classe', totalQuestions: 6, scorePercentage: 100, isCompleted: true),
        ],
      ),
      SchoolSubject(
        id: 'isl',
        title: 'Éducation Islamique',
        arabicTitle: 'التربية الإسلامية',
        imagePath: AppLottieRegistry.subjectIslamique,
        completionRate: 0.88,
        icon: Icons.mosque_rounded,
        primaryColor: const Color(0xFF1ABC9C),
        secondaryColor: const Color(0xFF16A085),
        availability: 'Tous niveaux',
        files: const [
          CourseFile(
            id: 'isl1',
            name: 'Sourates Courtes et Règles de Récitation.pdf',
            format: 'pdf',
            size: '2.1 Mo',
            chapter: 'Tafsir & Récitation',
            dateAdded: '02 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_i1', title: 'Quiz Sourate Al-Fatiha & Al-Ikhlas', totalQuestions: 8, scorePercentage: 92, isCompleted: true),
        ],
      ),
      SchoolSubject(
        id: 'art',
        title: 'Sport & Arts Plastiques',
        arabicTitle: 'التربية البدنية والفنية',
        imagePath: AppLottieRegistry.subjectSportArt,
        completionRate: 0.95,
        icon: Icons.palette_rounded,
        primaryColor: const Color(0xFFE84393),
        secondaryColor: const Color(0xFFFD79A8),
        availability: 'Tous niveaux',
        files: const [
          CourseFile(
            id: 'art1',
            name: 'Techniques de Dessin et Couleurs Primaires.pdf',
            format: 'pdf',
            size: '4.8 Mo',
            chapter: 'Arts Visuels',
            dateAdded: '01 Oct 2026',
          ),
        ],
        quizzes: const [
          SubjectQuiz(id: 'q_a1', title: 'Quiz Théorie des Couleurs', totalQuestions: 5, scorePercentage: 100, isCompleted: true),
        ],
      ),
    ];
  }

  void _openChildSelectorSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [
              BoxShadow(
                color: Color(0x1F000000),
                blurRadius: 24,
                offset: Offset(0, -8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2DCF8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Sélecteur d\'Espace Élève 🎒',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F1A3A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Basculez instantanément pour consulter les cours et devoirs de vos enfants.',
                style: TextStyle(fontSize: 13, color: Color(0xFF6E6A8A)),
              ),
              const SizedBox(height: 16),
              Column(
                children: _children.map((child) {
                  final isSelected = child.id == _activeChild.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () {
                        setState(() => _activeChild = child);
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? child.avatarBgColor.withOpacity(0.1)
                              : const Color(0xFFF7F5FE),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? child.avatarBgColor
                                : const Color(0xFFE6E2F3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: child.avatarBgColor,
                              child: Text(
                                child.avatarInitials,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Espace de ${child.name}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1F1A3A),
                                    ),
                                  ),
                                  Text(
                                    child.grade,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6E6A8A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle_rounded,
                                color: child.avatarBgColor,
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _openDownloadModal(SchoolSubject subject) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2DCF8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: subject.primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(subject.icon, color: subject.primaryColor, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cours & Fichiers — ${subject.title}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F1A3A),
                          ),
                        ),
                        Text(
                          '${subject.files.length} supports pédagogiques disponibles',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF6E6A8A)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: subject.files.length,
                  itemBuilder: (context, index) {
                    final file = subject.files[index];
                    final isPdf = file.format == 'pdf';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F5FE),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE6E2F3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isPdf
                                    ? const Color(0xFFFF5A6E).withOpacity(0.12)
                                    : const Color(0xFF4E9BF5).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isPdf ? Icons.picture_as_pdf_rounded : Icons.description_rounded,
                                color: isPdf ? const Color(0xFFFF5A6E) : const Color(0xFF4E9BF5),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    file.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1F1A3A),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${file.chapter} • ${file.size}',
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF6E6A8A)),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.file_download_rounded, color: Color(0xFF6C5CE7)),
                              onPressed: () {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Téléchargement démarré : ${file.name} 📥'),
                                    backgroundColor: const Color(0xFF6C5CE7),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openSubjectDetails(SchoolSubject subject) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.80,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2DCF8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1F1A3A),
                        ),
                      ),
                      Text(
                        subject.arabicTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: subject.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: subject.primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${(subject.completionRate * 100).toInt()}% complété',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: subject.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Quiz Interactifs & Exercices 📝',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F1A3A),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: subject.quizzes.length,
                  itemBuilder: (context, index) {
                    final quiz = subject.quizzes[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F5FE),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE6E2F3)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              quiz.isCompleted ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                              color: quiz.isCompleted ? const Color(0xFF2ECC71) : const Color(0xFFFF9F43),
                              size: 26,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    quiz.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1F1A3A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${quiz.totalQuestions} Questions • Score: ${quiz.scorePercentage}%',
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF6E6A8A)),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: subject.primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Lancement du quiz : ${quiz.title} ⚡'),
                                    backgroundColor: subject.primaryColor,
                                  ),
                                );
                              },
                              child: Text(quiz.isCompleted ? 'Revoir' : 'Démarrer'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    side: BorderSide(color: subject.primaryColor, width: 1.8),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _openDownloadModal(subject);
                  },
                  icon: Icon(Icons.file_download_rounded, color: subject.primaryColor),
                  label: Text(
                    'Voir les cours PDF/Word (${subject.files.length})',
                    style: TextStyle(
                      color: subject.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE8DFF5),
              Color(0xFFF4F0FD),
              Color(0xFFF0F4FF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── En-tête : Sélecteur d'enfant + Header Lottie Courses & Titre ──
              _buildHeaderSection(),

              const SizedBox(height: 12),

              // ── Grille des 9 Matières Scolaires avec Illustrations d'Arrière-Plan ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: GridView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: _subjects.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.82,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemBuilder: (context, index) {
                      final subject = _subjects[index];
                      return _buildSubjectCard(subject);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: _openChildSelectorSheet,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2DCF8), width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: _activeChild.avatarBgColor,
                        child: Text(
                          _activeChild.avatarInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Espace de ${_activeChild.name} (${_activeChild.grade})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F1A3A),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: Color(0xFF6C5CE7),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x15000000),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: _activeChild.avatarBgColor,
                  child: Text(
                    _activeChild.avatarInitials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continuer les révisions ! 📚✨',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F1A3A),
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Matières officielles du programme primaire tunisien',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6E6A8A),
                      ),
                    ),
                  ],
                ),
              ),
              const AppNetworkLottie(
                url: AppLottieRegistry.courses,
                width: 90,
                height: 90,
                fallbackIcon: Icons.menu_book_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(SchoolSubject subject) {
    final completionPercentage = (subject.completionRate * 100).toInt();

    return GestureDetector(
      onTap: () => _openSubjectDetails(subject),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 15,
              spreadRadius: 1,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Color(0x1F6C5CE7),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Image d'Illustration de la Matière (Top Cover) ──
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        subject.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: subject.primaryColor.withOpacity(0.15),
                            child: Icon(subject.icon, color: subject.primaryColor, size: 40),
                          );
                        },
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.45),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$completionPercentage%',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: subject.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Titre & Bouton de Téléchargement ──
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F1A3A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subject.arabicTitle,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: subject.primaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _openDownloadModal(subject),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F5FE),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE6E2F3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.file_download_rounded, size: 14, color: subject.primaryColor),
                            const SizedBox(width: 4),
                            const Text(
                              'Supports PDF',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F1A3A),
                              ),
                            ),
                          ],
                        ),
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
}
