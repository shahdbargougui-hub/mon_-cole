# 🏫 Mon École — Documentation Détaillée des Acteurs & Fonctions

Ce document décrit en détail les différents **acteurs** (rôles) de la plateforme, leurs cas d'utilisation, et l'ensemble des **fonctions** associées dans le backend et le frontend.

---

## 👥 Acteurs de la Plateforme

La plateforme "Mon École" s'articule autour de **4 rôles principaux** :

```mermaid
graph TD
    A[Administrateur / Direction] -->|Modère & Gère| B[Professeur]
    A -->|Valide & Gère| C[Parent]
    B -->|Enseigne & Évalue| D[Élève]
    C -->|Responsable de| D
    B <-->|Messagerie Sécurisée & Modérée par IA| C
    E[Assistant AI / Chatbot] -.->|Accompagne| B
    E -.->|Accompagne| C
    E -.->|Accompagne| A
```

---

## 1. 🔑 L'Administrateur (Admin / Direction)
L'administrateur gère l'établissement scolaire, les affectations pédagogiques, la sécurité et la modération de la plateforme.

### Fonctions & API associées :
*   **Tableau de bord & Statistiques (`getStats`)** :
    *   Visualisation des effectifs globaux, nombre de professeurs actifs, parents inscrits.
    *   Taux d'absence du jour, inscriptions en attente, alertes actives.
    *   Répartition graphique des élèves par niveau (`1AP` à `6AP`) et des rôles utilisateurs.
*   **Gestion des Élèves (`creerEleve`, `modifierEleve`, `supprimerEleve`, `getDossierEleve`)** :
    *   Création, modification et archivage des fiches élèves.
    *   Liaison multi-parents à un élève.
    *   Consultation du dossier scolaire complet : historique des notes, absences et bulletins.
*   **Gestion des Classes (`creerClasse`, `modifierClasse`, `supprimerClasse`, `setEmploiDuTemps`)** :
    *   Configuration des classes (ex: `3A`, `6B`), des coefficients et affectation des professeurs par matière.
    *   Édition et mise à jour de l'emploi du temps hebdomadaire de chaque classe.
*   **Gestion des Professeurs (`getProfesseurs`, `modifierProfesseur`)** :
    *   Création et modification des profils d'enseignants, gestion de leurs spécialités (matières).
*   **Gestion des Inscriptions (`getInscriptions`, `validerInscription`, `rejeterInscription`)** :
    *   Validation des nouveaux comptes parents (inscription avec dossier d'admission).
    *   Envoi de notifications en temps réel lors de l'approbation ou du rejet (avec motif).
*   **Suivi des Absences Professeurs (`getAbsencesProfesseurs`, `validerAbsenceProfesseur`)** :
    *   Suivi et justification des absences signalées par les professeurs.
*   **Gestion des Alertes & Urgences (`getAlertes`, `traiterAlerte`)** :
    *   Réception instantanée via Socket.io et emails des alertes de classe (ex: élève malade, incident).
    *   Marquage et archivage des alertes traitées.
*   **Diffusion d'Annonces (`creerAnnonce`, `supprimerAnnonce`)** :
    *   Envoi d'annonces ciblées (à tous, uniquement aux parents ou uniquement aux profs).
    *   Diffusion par notifications Push et Socket.io en temps réel.
*   **Modération Anti-Fraude (`getMessages`, `banirUtilisateur`)** :
    *   Accès à la messagerie signalée.
    *   Bannissement temporaire ou définitif des utilisateurs suspectés de corruption.

---

## 2. 👨‍🏫 Le Professeur (Enseignant)
Le professeur gère la scolarité de ses classes, communique avec les parents et alerte l'administration en cas d'urgence.

### Fonctions & API associées :
*   **Emploi du temps (`getEmploiDuTemps`)** :
    *   Consultation de son planning hebdomadaire personnalisé.
*   **Gestion des Cours (`getCours`, `ajouterCours`, `modifierCours`, `supprimerCours`)** :
    *   Mise en ligne de supports pédagogiques (PDF, Docx, images, URLs YouTube).
    *   Création de quiz interactifs associés aux cours.
*   **Carnet de Notes (`getNotes`, `ajouterNote`, `modifierNote`)** :
    *   Saisie des notes par élève, trimestre et type d'évaluation (écrite, orale, devoir, examen).
*   **Génération de Bulletins (`genererBulletin`)** :
    *   Calcul automatique des moyennes trimestrielles des élèves et génération de bulletins scolaires.
*   **Pointage des Absences (`getAbsences`, `pointerAbsence`, `justifierAbsence`)** :
    *   Appel en classe : pointage en temps réel des absences et des retards.
    *   Notification immédiate aux parents d'élèves concernés.
*   **Alertes d'Urgence (`envoyerAlerte`)** :
    *   Déclenchement d'alertes instantanées (ex: élève malade vers l'infirmerie, ou incident disciplinaire vers l'administration).
*   **Messagerie Sécurisée (`getMessages`, `envoyerMessage`)** :
    *   Discussions avec les parents d'élèves de sa classe.
    *   *Modération IA intégrée* : Analyse des messages en temps réel.

---

## 3. 👪 Le Parent d'Élève
Le parent suit le parcours scolaire de ses enfants, vérifie leur assiduité, télécharge les cours et communique avec l'équipe pédagogique.

### Fonctions & API associées :
*   **Espace Enfants (`getEnfants`, `switchEnfant`)** :
    *   Visualisation globale et bascule rapide entre les profils de ses différents enfants.
*   **Suivi Pédagogique (`getEmploiDuTemps`, `getNotes`, `getAbsences`, `getBulletins`)** :
    *   Consultation de l'emploi du temps, carnet de notes et relevé d'absences.
    *   *Règle de visibilité des notes* : Les notes d'un trimestre ne s'affichent que lorsque **tous les professeurs** de la classe ont fini de saisir leurs évaluations, garantissant une cohérence globale.
    *   Téléchargement officiel des bulletins trimestriels en format PDF.
*   **Espace Cours (`getCours`, `telechargerCours`)** :
    *   Accès aux ressources partagées par les enseignants, téléchargement de fichiers et visionnage de vidéos.
*   **Géolocalisation GPS & Geofencing (`getLocalisation`, `mettreAJourLocalisation`)** :
    *   Suivi en temps réel de la position de l'enfant (via l'application élève).
    *   Alerte automatique (entrée/sortie) dès que l'élève franchit le périmètre de sécurité de l'école (rayon de 200m).
*   **Messagerie Sécurisée & Liste des Professeurs (`getProfesseurs`, `getMessages`, `envoyerMessage`)** :
    *   Consultation de la liste des professeurs assignés à ses enfants.
    *   Lancement de discussions privées avec un enseignant.

---

## 4. 🤖 L'Assistant AI & Modérateur Anti-Fraude
Acteur transversal contrôlé par l'intelligence artificielle (Intégration Gemini & API Cloudflare).

### Fonctions :
*   **Chatbot d'Accompagnement (`sendMessageToChatbot`)** :
    *   Disponible pour répondre aux questions des parents et des enseignants sur l'application ou l'organisation scolaire.
*   **Soutien Proactif (`generateProactiveSupportMessage`)** :
    *   Génération automatique de messages d'accompagnement bienveillants et de conseils de révision destinés aux parents lorsqu'une mauvaise note est saisie.
*   **Modération Anti-Fraude / Anti-Corruption (`analyserMessage`)** :
    *   Scrutin automatique de chaque message échangé entre parents et professeurs.
    *   Détection de transactions financières douteuses pour modifier des notes (corruption).
    *   Recherche linguistique de plus de **100 mots-clés en Arabe, Français et Derja tunisienne** (ex: *Jaâla (جعالة)*, *Hwija (حويجة)*, *Régler la note*, *Sous la table*).
    *   Normalisation de l'arabe et scoring dynamique (multiplicateur si combinaison d'un terme financier et d'un verbe d'action comme *بدل النوت*).
    *   **Actions lors d'un signalement** :
        1. Insertion immédiate d'un message d'avertissement officiel du système dans la conversation.
        2. Signalement visuel du message dans l'interface (bordure rouge/alerte).
        3. Notification immédiate à l'administration via Socket.io.
        4. Consignation de la preuve dans le tableau de modération.

---

## 🛡️ Protocoles & Sécurité
1.  **Authentification & OTP** : Inscription sécurisée avec envoi de code OTP par email, support de la connexion directe par mot de passe ou via Google OAuth (OAuth2).
2.  **Protection des Données (JWT)** : JSON Web Tokens pour l'accès aux routes API avec distinction stricte des droits par rôle (`protect`, `autoriser('admin')`).
3.  **Temps réel (Socket.io)** : Toutes les alertes critiques, annonces et messages instantanés transitent par des Rooms Socket dédiées (`role:admin`, `user:id`).
4.  **Canaux de Notification Globaux (Nouveauté)** :
    *   **In-App Overlay (Slide-Down Banner)** : Les notifications reçues en temps réel via Socket.io glissent depuis le haut de l'écran avec une animation fluide (style Instagram/Facebook). L'utilisateur peut cliquer dessus pour y accéder.
    *   **Double envoi E-mail** : Toute notification générée en base de données déclenche immédiatement l'envoi automatique d'un e-mail (via Nodemailer) détaillant le titre et le contenu de l'alerte à l'adresse e-mail de l'utilisateur.
