import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khedma/src/app.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';

Widget buildSubject({Locale locale = const Locale('ar')}) {
  return ProviderScope(
    overrides: [
      serviceRepositoryProvider.overrideWithValue(
        FakeServiceRepository(latency: Duration.zero),
      ),
    ],
    child: KhedmaApp(localeOverride: locale),
  );
}

void main() {
  testWidgets('defaults to an RTL Arabic layout', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    final directionality = tester.widget<Directionality>(
      find.byType(Directionality).first,
    );
    expect(directionality.textDirection, TextDirection.rtl);
    expect(find.text('الخدمات الحكومية'), findsOneWidget);
  });

  testWidgets('lists services with their Arabic names', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('تجديد جواز السفر'), findsOneWidget);
    expect(find.text('إصدار بطاقة الرقم القومي'), findsOneWidget);
  });

  testWidgets('renders the full catalog', (tester) async {
    // A tall test surface so every card is laid out without scrolling:
    // this test asserts content, not scroll mechanics.
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('تجديد جواز السفر'), findsOneWidget);
    expect(find.text('الاستعلام عن المعاش'), findsOneWidget);
    expect(find.text('قيد في السجل التجاري'), findsOneWidget);
  });

  testWidgets('service cards announce themselves to screen readers', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    final card = find.bySemanticsLabel(
      RegExp('تجديد جواز السفر.*افتح تفاصيل الخدمة'),
    );
    expect(card, findsOneWidget);
  });

  testWidgets('search filters the list', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'معاش');
    await tester.pumpAndSettle();

    expect(find.text('الاستعلام عن المعاش'), findsOneWidget);
    expect(find.text('تجديد جواز السفر'), findsNothing);
  });

  testWidgets('opens the detail screen with required documents', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('تجديد جواز السفر'));
    await tester.pumpAndSettle();

    expect(find.text('المستندات المطلوبة'), findsOneWidget);
    expect(find.text('جواز السفر الحالي'), findsOneWidget);
  });

  testWidgets('renders at 2x text scale without overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('switches to an LTR English layout', (tester) async {
    await tester.pumpWidget(buildSubject(locale: const Locale('en')));
    await tester.pumpAndSettle();

    final directionality = tester.widget<Directionality>(
      find.byType(Directionality).first,
    );
    expect(directionality.textDirection, TextDirection.ltr);
    expect(find.text('Government services'), findsOneWidget);
    expect(find.text('Passport renewal'), findsOneWidget);
  });
}
