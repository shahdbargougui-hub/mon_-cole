/**
 * Système de thème centralisé pour l'application Mon École.
 * Définit la palette officielle en mode Clair (Light) et Mode Sombre (Dark),
 * ainsi que les utilitaires d'accès aux couleurs par rôle.
 */

export interface ColorPalette {
  // Couleurs par rôle utilisateur
  roleAdmin: string;
  roleTeacher: string;
  roleParent: string;

  // Structure et arrière-plans (Fond & Cartes)
  background: string;
  surface: string;
  surfaceSecondary: string;

  // Typographie & Textes
  textPrimary: string;
  textSecondary: string;
  textMuted: string;

  // Séparateurs & Bordures
  border: string;
  borderLight: string;

  // Couleurs sémantiques et de statut (WCAG AA)
  statusSuccess: string;
  statusError: string;
  statusWarning: string;
  statusInfo: string;

  // Éléments interactifs
  inputFill: string;
  cardShadow: string;
}

export const lightColors: ColorPalette = {
  // Rôles - Palette PAOLUMU
  roleAdmin: '#3C21B7',    // Violet / Indigo Royal PAOLUMU
  roleTeacher: '#8B63DA',  // Violet Moyen PAOLUMU
  roleParent: '#CB98ED',   // Lilas Doux PAOLUMU

  // Fonds & Surfaces
  background: '#F6F4FB',   // Fond teinté lilas ultra-doux
  surface: '#FFFFFF',      // Cartes blanc pur
  surfaceSecondary: '#EFEBF8',

  // Textes
  textPrimary: '#1E1035',  // Violet sombre pour lisibilité maximale
  textSecondary: '#65587A',// Gris-violet moyen
  textMuted: '#9A8EA8',    // Violet estompé

  // Bordures
  border: '#CFCBD2',       // Gris-lilas clair PAOLUMU
  borderLight: '#EAE6EE',

  // Sémantiques (Statuts)
  statusSuccess: '#16A34A',// Vert
  statusError: '#DC2626',  // Rouge
  statusWarning: '#D97706',// Ambre / Alerte anti-fraude
  statusInfo: '#8B63DA',   // Violet info PAOLUMU

  // Formulaires & Ombres
  inputFill: '#F1EDF8',
  cardShadow: 'rgba(60, 33, 183, 0.08)',
};

export const darkColors: ColorPalette = {
  // Rôles - Palette MOON
  roleAdmin: '#6667AB',    // Violet Ardoise MOON
  roleTeacher: '#7B337E',  // Magenta Profond MOON
  roleParent: '#9B519E',   // Prune Vif MOON

  // Fonds & Surfaces (Style MOON)
  background: '#210635',   // Violet Minuit MOON
  surface: '#420D4B',      // Prune Sombre MOON
  surfaceSecondary: '#330A3B',

  // Textes
  textPrimary: '#F5D5E0',  // Rose Lavande Doux MOON
  textSecondary: '#B89EB5',// Lavande ombrée
  textMuted: '#806382',    // Plum dégradé

  // Bordures
  border: '#571661',       // Bordure Prune MOON
  borderLight: '#420D4B',

  // Sémantiques (Haute visibilité sur fond sombre - WCAG AA)
  statusSuccess: '#34D399',// Émeraude vif
  statusError: '#F87171',  // Corail vif
  statusWarning: '#FBBF24',// Ambre éclatant
  statusInfo: '#6667AB',   // Violet ardoise MOON

  // Formulaires & Ombres
  inputFill: '#330A3B',
  cardShadow: 'rgba(0, 0, 0, 0.50)',
};

export const theme = {
  light: lightColors,
  dark: darkColors,
};

/**
 * Retourne la palette de couleurs appropriée selon le mode actif.
 * 
 * @param isDark Booléen indiquant si le mode sombre est actif.
 * @returns ColorPalette La palette de couleurs correspondante.
 */
export function getThemeColors(isDark: boolean): ColorPalette {
  return isDark ? darkColors : lightColors;
}
