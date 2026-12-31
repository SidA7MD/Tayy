import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tayy_ui/tayy_ui.dart';

/// Every component once, in French and Arabic, at normal text size and at 1.3 (docs/05-mobile.md, "Picture").
/// To change a picture on purpose: run CI, take the picture it uploads, and put it in test/goldens.
void main() {
  const texts = {
    'fr': (
      title: 'Commande TY-2481',
      amount: '638\u00a0MRU',
      second: 'Collecte demain, 14 h – 16 h',
      steps: ['Sacs', 'Créneau', 'Adresse', 'Résumé'],
      badges: ['À envoyer', 'En route', 'Lavage', 'Prête', 'Problème'],
      field: 'Numéro de téléphone',
      primary: 'Continuer',
      outline: 'Changer',
    ),
    'ar': (
      title: 'طلب TY-2481',
      amount: '638\u00a0أوقية',
      second: 'الاستلام غداً، 14 – 16',
      steps: ['الأكياس', 'الموعد', 'العنوان', 'الملخص'],
      badges: ['استلام', 'ملغى', 'إيداع', 'توصيل', 'مشكلة'],
      field: 'رقم الهاتف',
      primary: 'متابعة',
      outline: 'تغيير',
    ),
  };

  for (final MapEntry(key: language, value: t) in texts.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('components in $language at text size $scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 760) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: tayyTheme(),
            home: Directionality(
              textDirection: language == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: MediaQuery(
                data: MediaQueryData(
                  size: const Size(390, 760),
                  textScaler: TextScaler.linear(scale),
                ),
                child: Scaffold(
                  body: SafeArea(
                    child: ListView(
                      padding: const EdgeInsetsDirectional.all(16),
                      children: [
                        TayyStepper(steps: t.steps, current: 1),
                        const SizedBox(height: 16),
                        TayyCard(
                          selected: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.title, style: TayyText.name),
                              Text(t.second, style: TayyText.second),
                              const SizedBox(height: 8),
                              Text(t.amount, style: TayyText.amount),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TayyCard(child: Text(t.second, style: TayyText.body)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final (i, tone) in BadgeTone.values.indexed)
                              TayyBadge(label: t.badges[i], tone: tone),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TayyField(
                          label: t.field,
                          ltr: true,
                          controller: TextEditingController(
                            text: '+222 22 00 00 31',
                          ),
                        ),
                        const SizedBox(height: 16),
                        TayyButton(label: t.primary, onPressed: () {}),
                        const SizedBox(height: 8),
                        TayyButton.outline(label: t.outline, onPressed: () {}),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        if (Platform.isLinux) {
          await expectLater(
            find.byType(Scaffold),
            matchesGoldenFile('goldens/components_${language}_$scale.png'),
          );
        } else {
          markTestSkipped('Pictures are compared on Linux only, as in CI.');
        }
      });
    }
  }
}
