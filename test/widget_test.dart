// Test de base : verifie que l'application se construit et affiche le titre.
import 'package:flutter_test/flutter_test.dart';

import 'package:magazine_infos/main.dart';

void main() {
  testWidgets('L application affiche le titre de la barre',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MonApplication());
    await tester.pump();

    expect(find.text('Gestion des redacteurs'), findsOneWidget);
    expect(find.text('Ajouter un Redacteur'), findsOneWidget);
  });
}
