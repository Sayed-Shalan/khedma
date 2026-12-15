import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khedma/src/app.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';
import 'package:khedma/src/core/l10n/locale_controller.dart';
import 'package:khedma/src/core/prefs/prefs_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences prefs;

List<Override> overrides() => [
  serviceRepositoryProvider.overrideWithValue(
    FakeServiceRepository(latency: Duration.zero),
  ),
  sharedPreferencesProvider.overrideWithValue(prefs),
];

Widget buildSubject({Locale locale = const Locale('ar')}) {
  return ProviderScope(
    overrides: overrides(),
    child: KhedmaApp(localeOverride: locale),
  );
}

/// The app as it starts in production: no pinned locale, so it uses whatever
/// the citizen last chose.
Widget buildUnpinned() {
  return ProviderScope(overrides: overrides(), child: const KhedmaApp());
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('a chosen language survives a relaunch', (tester) async {
    // Arabic is the app's default; the point of this test is what happens
    // after the citizen picks the other language.
    await prefs.setString(LocaleController.prefsKey, 'ar');
    await tester.pumpWidget(buildUnpinned());
    await tester.pumpAndSettle();
    expect(find.text('الخدمات الحكومية'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Government services'), findsOneWidget);
    expect(prefs.getString(LocaleController.prefsKey), 'en');
    final direction = tester.widget<Directionality>(
      find.byType(Directionality).first,
    );
    expect(direction.textDirection, TextDirection.ltr);

    // A relaunch reads the stored choice on the first frame instead of
    // starting in Arabic and flipping.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(buildUnpinned());
    await tester.pumpAndSettle();
    expect(find.text('Government services'), findsOneWidget);
  });

  testWidgets('narrows the catalogue to the chosen category', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'الصحة'));
    await tester.pumpAndSettle();

    expect(find.text('بطاقة التأمين الصحي الشامل'), findsOneWidget);
    expect(find.text('تجديد جواز السفر'), findsNothing);
    expect(find.text('الاستعلام عن المعاش'), findsNothing);

    // "All" is the way back, and it is selected again.
    await tester.tap(find.widgetWithText(FilterChip, 'الكل'));
    await tester.pumpAndSettle();
    expect(find.text('تجديد جواز السفر'), findsOneWidget);
    expect(find.text('الاستعلام عن المعاش'), findsOneWidget);
  });

  testWidgets('a category and a search narrow together', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'بطاقة');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'الأحوال المدنية'));
    await tester.pumpAndSettle();

    // The national ID card matches both the query and the category; the
    // health card matches the query but not the category.
    expect(find.text('إصدار بطاقة الرقم القومي'), findsOneWidget);
    expect(find.text('بطاقة التأمين الصحي الشامل'), findsNothing);
  });

  testWidgets('an empty result explains itself and clears the filters', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'مفيش');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'الصحة'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد خدمات مطابقة'), findsOneWidget);
    expect(
      find.text('لا توجد خدمة مطابقة. جرّب كلمة أخرى أو أزل عوامل التصفية.'),
      findsOneWidget,
    );

    await tester.tap(find.text('إزالة التصفية'));
    await tester.pumpAndSettle();

    // The list is back, the box is empty and "All" is selected again.
    expect(find.text('تجديد جواز السفر'), findsOneWidget);
    expect(find.text('مفيش'), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, isEmpty);
  });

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
