import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'fakes.dart';

/// النقد معي: from the customers' money to the office, and the days before.
void main() {
  late RoundServer server;

  setUp(() => server = RoundServer());

  Future<void> open(WidgetTester tester, {String language = 'fr'}) =>
      openApp(tester, server, language: language, tokens: signedIn());

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  testWidgets('he counts, sees a gap, and the office is told', (tester) async {
    await open(tester);
    await tap(tester, 'Ma caisse');
    expect(find.text('2\u00a0340\u00a0MRU'), findsNWidgets(2)); // total, line
    expect(find.text('1 paiement reçu'), findsOneWidget);

    await tap(tester, 'Remettre l’argent');
    await tester.enterText(find.byType(TextField), '2330');
    await tester.pump();
    expect(find.textContaining('Il manque 10\u00a0MRU'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '2340');
    await tester.pump();
    expect(find.textContaining('Il manque'), findsNothing);
    await tap(tester, 'J’ai remis l’argent au bureau');

    expect(
      RoundServer.body(
        server.seen.lastWhere((r) => r.method == 'POST'),
      )['declared'],
      2340,
    );
    expect(find.text('Le bureau compte votre remise'), findsOneWidget);
    expect(find.text('0\u00a0MRU'), findsOneWidget);
    expect(find.text('Remettre l’argent'), findsNothing);
  });

  testWidgets('a refusal is said, and the amount stays', (tester) async {
    server.on(
      'POST',
      '/driver/cash/handovers',
      (_) => (409, problem('handover_open', 409)),
    );
    await open(tester);
    await tap(tester, 'Ma caisse');
    await tap(tester, 'Remettre l’argent');
    await tester.enterText(find.byType(TextField), '2340');
    await tester.pump();
    await tap(tester, 'J’ai remis l’argent au bureau');
    expect(
      find.text('Le bureau n’a pas encore compté la remise précédente.'),
      findsOneWidget,
    );
    expect(find.text('2340'), findsOneWidget);
  });

  testWidgets('what the office counted before', (tester) async {
    await open(tester);
    await tap(tester, 'Ma caisse');
    await tap(tester, 'Mes remises');
    expect(find.text('1\u00a0190\u00a0MRU'), findsOneWidget);
    expect(find.text('Manque'), findsOneWidget);
  });

  testWidgets('his days, without the names of the customers', (tester) async {
    await open(tester);
    await tap(tester, 'Mon profil');
    await tap(tester, 'Mes journées');
    expect(find.text('Janvier 2027'), findsOneWidget);
    expect(find.text('2 missions'), findsOneWidget);
    await tap(tester, 'Lundi 4 janvier');
    expect(find.text('Livraison · \u2066TY-2466\u2069'), findsOneWidget);
    expect(find.text('Collecte · \u2066TY-2470\u2069'), findsOneWidget);

    await tester.tap(find.byTooltip('Mois précédent'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune mission terminée ce mois-ci.'), findsOneWidget);
  });

  testWidgets('in Arabic', (tester) async {
    await open(tester, language: 'ar');
    await tap(tester, 'النقد');
    expect(find.text('2\u00a0340\u00a0أوقية'), findsNWidgets(2));
    expect(find.text('دفعة واحدة'), findsOneWidget);
  });
}
