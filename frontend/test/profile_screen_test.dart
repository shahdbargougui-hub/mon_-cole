import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mon_ecole/core/providers/auth_provider.dart';
import 'package:mon_ecole/core/providers/locale_provider.dart';
import 'package:mon_ecole/core/theme/theme_provider.dart';
import 'package:mon_ecole/features/profile/unified_profile_screen.dart';
import 'package:mon_ecole/shared/models/user_model.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('UnifiedProfileScreen affiche correctement le profil Parent avec le sélecteur d\'enfants', (WidgetTester tester) async {
    final authProvider = AuthProvider();
    final localeProvider = LocaleProvider();
    final themeProvider = ThemeProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ],
        child: const MaterialApp(
          home: UnifiedProfileScreen(role: UserRole.parent),
        ),
      ),
    );

    await tester.pump();

    // Vérifie la présence des éléments clés du header et du menu
    expect(find.text('Nadia Ben Ammar'), findsOneWidget);
    expect(find.text('Parent'), findsOneWidget);
    expect(find.text('Modifier le profil'), findsOneWidget);
    expect(find.text('Mes statistiques'), findsOneWidget);
    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Assistant IA'), findsOneWidget);
    expect(find.text('Documents d\'inscription'), findsOneWidget);
    expect(find.text('Aide'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);

    // Vérifie le sélecteur d'enfants pour le parent
    expect(find.text('Youssef'), findsOneWidget);
  });

  testWidgets('UnifiedProfileScreen affiche correctement le profil Professeur', (WidgetTester tester) async {
    final authProvider = AuthProvider();
    await authProvider.updateProfile(UserModel.mockTeacher);

    final localeProvider = LocaleProvider();
    final themeProvider = ThemeProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ],
        child: const MaterialApp(
          home: UnifiedProfileScreen(role: UserRole.professeur),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Mme. Salma Ben Ali'), findsOneWidget);
    expect(find.text('Professeur'), findsOneWidget);
    expect(find.text('Mathématiques & Sciences'), findsOneWidget);
    expect(find.text('Modifier le profil'), findsOneWidget);
    expect(find.text('Mes statistiques'), findsOneWidget);

    // Les documents d'inscription ne doivent pas être visibles pour le professeur
    expect(find.text('Documents d\'inscription'), findsNothing);
  });
}
