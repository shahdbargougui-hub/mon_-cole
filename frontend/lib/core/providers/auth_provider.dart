import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/models/user_model.dart';

/// Fournisseur d'état centralisé pour la session et l'authentification utilisateur (AuthProvider).
/// 
/// Gère le profil de l'utilisateur connecté, la persistance sécurisée des jetons JWT
/// (`FlutterSecureStorage`), la sélection d'enfants pour les parents et la synchronisation du profil.
class AuthProvider extends ChangeNotifier {
  static const String _tokenKey = 'jwt_token';
  static const String _refreshTokenKey = 'jwt_refresh_token';
  static const String _userCacheKey = 'cached_user_profile';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _jwtToken;
  String? _refreshToken;

  /// Retourne l'utilisateur actuellement connecté ou un profil par défaut.
  UserModel get currentUser =>
      _currentUser ?? UserModel.mockParent;

  /// Indique si un utilisateur est actuellement authentifié.
  bool get isAuthenticated => _currentUser != null;

  /// Indique si une opération asynchrone (connexion, sauvegarde) est en cours.
  bool get isLoading => _isLoading;

  /// Retourne le token JWT d'accès actuel.
  String? get jwtToken => _jwtToken;

  /// Constructeur initialisant l'utilisateur par défaut et tentant de restaurer la session.
  AuthProvider() {
    _currentUser = UserModel.mockParent; // Défaut parent pour démarrer
    _restoreSession();
  }

  /// Restaure la session précédente depuis le stockage sécurisé et SharedPreferences.
  /// 
  /// @return Future<void>
  Future<void> _restoreSession() async {
    try {
      _jwtToken = await _secureStorage.read(key: _tokenKey);
      _refreshToken = await _secureStorage.read(key: _refreshTokenKey);

      final prefs = await SharedPreferences.getInstance();
      final userJsonStr = prefs.getString(_userCacheKey);
      if (userJsonStr != null) {
        final Map<String, dynamic> userMap = jsonDecode(userJsonStr);
        _currentUser = UserModel.fromJson(userMap);
        notifyListeners();
      }
    } catch (_) {
      // Ignorer silencieusement si la restauration échoue
    }
  }

  /// Définit l'utilisateur courant selon le rôle choisi lors de la connexion.
  /// 
  /// @param role Le rôle utilisateur ('parent' ou 'professeur').
  /// @param email L'adresse e-mail optionnelle saisie.
  /// @return Future<void>
  Future<void> loginWithRole(UserRole role, {String? email}) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    if (role == UserRole.professeur) {
      _currentUser = UserModel.mockTeacher.copyWith(
        email: email ?? UserModel.mockTeacher.email,
      );
    } else {
      _currentUser = UserModel.mockParent.copyWith(
        email: email ?? UserModel.mockParent.email,
      );
    }

    _jwtToken = 'jwt_token_sample_${DateTime.now().millisecondsSinceEpoch}';
    _refreshToken = 'jwt_refresh_sample_${DateTime.now().millisecondsSinceEpoch}';

    await _secureStorage.write(key: _tokenKey, value: _jwtToken);
    await _secureStorage.write(key: _refreshTokenKey, value: _refreshToken);

    await _saveUserToPrefs();

    _isLoading = false;
    notifyListeners();
  }

  /// Change instantanément l'enfant sélectionné pour le compte parent (cahier des charges 5.1).
  /// 
  /// @param index L'index de l'enfant dans la liste.
  /// @return void
  /// @sideEffects Met à jour l'utilisateur et déclenche la reconstruction des vues.
  void selectChild(int index) {
    if (_currentUser == null) return;
    if (index >= 0 && index < _currentUser!.children.length) {
      _currentUser = _currentUser!.copyWith(selectedChildIndex: index);
      notifyListeners();
      _saveUserToPrefs();
    }
  }

  /// Met à jour les informations du profil utilisateur.
  /// 
  /// @param updatedUser La nouvelle instance contenant les données modifiées.
  /// @return Future<void>
  Future<void> updateProfile(UserModel updatedUser) async {
    _currentUser = updatedUser;
    notifyListeners();
    await _saveUserToPrefs();
  }

  /// Met à jour la photo de profil de l'utilisateur (cahier des charges 1.2).
  /// 
  /// @param photoPath URL ou chemin local de la photo.
  /// @return Future<void>
  Future<void> updatePhoto(String photoPath) async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(photoProfil: photoPath);
    notifyListeners();
    await _saveUserToPrefs();
  }

  /// Supprime la photo de profil personnalisée.
  /// 
  /// @return Future<void>
  Future<void> removePhoto() async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(photoProfil: '');
    notifyListeners();
    await _saveUserToPrefs();
  }

  /// Sauvegarde les informations de l'utilisateur dans SharedPreferences.
  /// 
  /// @return Future<void>
  Future<void> _saveUserToPrefs() async {
    try {
      if (_currentUser == null) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userCacheKey, jsonEncode(_currentUser!.toJson()));
    } catch (_) {}
  }

  /// Révoque les jetons d'accès et réinitialise la session (Déconnexion complète).
  /// 
  /// Supprime les jetons JWT et Refresh token de `FlutterSecureStorage` et nettoie les préférences locales.
  /// @return Future<void>
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _secureStorage.delete(key: _tokenKey);
      await _secureStorage.delete(key: _refreshTokenKey);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userCacheKey);
    } catch (_) {}

    _jwtToken = null;
    _refreshToken = null;
    _currentUser = null;
    _isLoading = false;
    notifyListeners();
  }
}
