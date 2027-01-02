import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'fakes.dart';

/// مستحقاتي: what waits, what was paid, and every job that was finished.
void main() {
  late LaundryServer server;

  setUp(() => server = LaundryServer());

  Future<void> open(WidgetTester tester, {String language = 'fr'}) =>
      openApp(tester, server, language: language, tokens: signedIn());

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  testWidgets('the money that waits is the sum of its days', (tester) async {
    await open(tester);
    await tap(tester, 'Mes gains');

    expect(find.text('22\u00a0560\u00a0MRU'), findsOneWidget);
    expect(find.text('Prochain versement : jeudi 7 janvier'), findsOneWidget);
    expect(find.text('Lundi 4 janvier'), findsOneWidget);
    expect(find.text('11 commandes · 201 pièces'), findsOneWidget);
    expect(find.text('16\u00a0530\u00a0MRU'), findsOneWidget);

    // Paid on Thursday, for the orders until Wednesday midnight.
    expect(find.textContaining('jusqu’au 30 décembre'), findsOneWidget);
    await tap(tester, '31\u00a0200\u00a0MRU');
    expect(find.text('2 commandes'), findsOneWidget);
    expect(find.text('560\u00a0MRU'), findsOneWidget);
  });

  testWidgets('a finished job is found by its month or by its number', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Travaux terminés');
    expect(find.text('Janvier 2027'), findsOneWidget);
    expect(find.text('\u2066TY-2490\u2069'), findsOneWidget);
    expect(find.text('En attente'), findsOneWidget);

    await tester.tap(find.byTooltip('Mois précédent'));
    await tester.pumpAndSettle();
    expect(find.text('Décembre 2026'), findsOneWidget);
    expect(find.text('Aucun travail terminé ce mois-ci.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '2466');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('\u2066TY-2466\u2069'), findsOneWidget);
    expect(find.text('Payé'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '999');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Aucune commande avec ce numéro.'), findsOneWidget);
  });

  testWidgets('a finished job shows its count, and never the customer', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Travaux terminés');
    await tap(tester, '\u2066TY-2490\u2069');
    expect(find.text('600\u00a0MRU'), findsOneWidget);
    expect(find.text('\u20664 × 50\u2069'), findsOneWidget);
    expect(find.text('Boubou'), findsOneWidget);
  });

  testWidgets('without network the page says so and tries again', (
    tester,
  ) async {
    final answer = server.answers['GET /laundry/earnings']!;
    server.on('GET', '/laundry/earnings', (_) => (500, problem('x', 500)));
    await open(tester);
    await tap(tester, 'Mes gains');
    expect(find.text('Réessayer'), findsOneWidget);
    server.on('GET', '/laundry/earnings', answer);
    await tap(tester, 'Réessayer');
    expect(find.text('22\u00a0560\u00a0MRU'), findsOneWidget);
  });

  testWidgets('the money is on the first screen, with the last finished jobs', (
    tester,
  ) async {
    server.jobs['o1'] = {
      ...LaundryServer.job('o1', 'TY-2481', state: 'washing'),
      'pieces': 2,
      'amount': 100,
    };
    await open(tester);
    expect(find.text('100\u00a0MRU'), findsOneWidget); // on the job itself
    await tap(tester, '22\u00a0560\u00a0MRU');

    expect(find.text('Derniers travaux terminés'), findsOneWidget);
    expect(find.text('Gagné ce mois-ci'), findsOneWidget);
    expect(find.text('En lavage maintenant'), findsOneWidget);
    expect(find.text('100\u00a0MRU'), findsOneWidget);
    await tap(tester, '\u2066TY-2490\u2069');
    expect(find.text('Ce travail vous rapporte'), findsOneWidget);
  });

  testWidgets('in Arabic', (tester) async {
    await open(tester, language: 'ar');
    await tap(tester, 'مستحقاتي');
    expect(find.text('22\u00a0560\u00a0أوقية'), findsOneWidget);
    expect(find.text('مدفوع'), findsOneWidget);
    expect(find.textContaining('طلب واحد'), findsOneWidget);
  });
}
