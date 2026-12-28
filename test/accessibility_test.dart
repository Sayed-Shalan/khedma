import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/app.dart';
import 'package:khedma/src/application/domain/service_application.dart';
import 'package:khedma/src/application/presentation/application_detail_screen.dart';
import 'package:khedma/src/application/data/local_application_repository.dart';
import 'package:khedma/src/application/data/providers.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';
import 'package:khedma/src/core/prefs/prefs_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Accessibility audit: every primary screen must pass Flutter's
/// accessibility guidelines in both locales, and must not overflow at
/// 2x text scale. These tests are the regression net for the project's
/// accessibility-first claim.
late SharedPreferences prefs;

Widget buildSubject({Locale locale = const Locale('ar'), Widget? home}) {
  return ProviderScope(
    overrides: [
      serviceRepositoryProvider.overrideWithValue(
        FakeServiceRepository(latency: Duration.zero),
      ),
      applicationRepositoryProvider.overrideWithValue(
        LocalApplicationRepository(submissionLatency: Duration.zero),
      ),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
    child: home == null
        ? KhedmaApp(localeOverride: locale)
        : MaterialApp(
            locale: locale,
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: home,
          ),
  );
}

Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('catalog screen', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets('meets accessibility guidelines ($locale)', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildSubject(locale: locale));
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('service detail screen', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets('meets accessibility guidelines ($locale)', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildSubject(locale: locale));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Card).first);
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('application form', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets('meets accessibility guidelines ($locale)', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildSubject(locale: locale));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Card).first);
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(
            locale.languageCode == 'ar' ? 'ابدأ الطلب' : 'Start application',
          ),
        );
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('appointment booking screen', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets('meets accessibility guidelines ($locale)', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildSubject(locale: locale));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Card).first);
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(
            locale.languageCode == 'ar' ? 'احجز موعد' : 'Book an appointment',
          ),
        );
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('my appointments screen', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets('meets accessibility guidelines ($locale)', (tester) async {
        SharedPreferences.setMockInitialValues({
          'khedma_appointments':
              '[{"serviceId":"passport-renewal","officeId":"cairo","day":"2027-01-05T00:00:00.000","timeSlot":"10:00","confirmationCode":"424242"}]',
        });
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildSubject(locale: locale));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byTooltip(
            locale.languageCode == 'ar' ? 'مواعيدي' : 'My appointments',
          ),
        );
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('cancelled appointment', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets('meets accessibility guidelines ($locale)', (tester) async {
        SharedPreferences.setMockInitialValues({
          'khedma_appointments':
              '[{"serviceId":"passport-renewal","officeId":"cairo","day":"2027-01-05T00:00:00.000","timeSlot":"10:00","confirmationCode":"424242","cancelledAt":"2026-12-20T09:00:00.000"}]',
        });
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildSubject(locale: locale));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byTooltip(
            locale.languageCode == 'ar' ? 'مواعيدي' : 'My appointments',
          ),
        );
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('past appointment', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets('meets accessibility guidelines ($locale)', (tester) async {
        // A date before today, so the card lands in the past section rather
        // than the upcoming one.
        final past = DateTime.now().subtract(const Duration(days: 30));
        final day = DateTime(past.year, past.month, past.day).toIso8601String();
        SharedPreferences.setMockInitialValues({
          'khedma_appointments':
              '[{"serviceId":"passport-renewal","officeId":"cairo","day":"$day","timeSlot":"10:00","confirmationCode":"424242"}]',
        });
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildSubject(locale: locale));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byTooltip(
            locale.languageCode == 'ar' ? 'مواعيدي' : 'My appointments',
          ),
        );
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        // A past appointment is history: its seat is gone, so neither the
        // cancel action nor the rebook action belongs on it.
        expect(
          find.text(locale.languageCode == 'ar' ? 'إلغاء الموعد' : 'Cancel'),
          findsNothing,
        );
        expect(
          find.text(
            locale.languageCode == 'ar'
                ? 'احجز هذا الموعد مرة أخرى'
                : 'Book this slot again',
          ),
          findsNothing,
        );
        handle.dispose();
      });
    }
  });

  group('text scaling', () {
    testWidgets('application form renders at 2x text scale without overflow', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildSubject(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Card).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ابدأ الطلب'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('الرقم القومي'), findsOneWidget);
    });

    testWidgets('application details render at 2x text scale', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = (await tester.runAsync(
        () => FakeServiceRepository(latency: Duration.zero).listServices(),
      ))!.first;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildSubject(
            home: ApplicationDetailScreen(
              application: ServiceApplication(
                serviceId: service.id,
                fullName: 'سيد شعلان',
                nationalId: '29501011234567',
                phone: '01120207774',
                status: ApplicationStatus.submitted,
                referenceNumber: '20261216-482913',
                submittedAt: DateTime.utc(2026, 12, 16, 8),
              ),
              service: service,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('تفاصيل الطلب'), findsOneWidget);
    });

    testWidgets('my appointments render at 2x text scale', (tester) async {
      SharedPreferences.setMockInitialValues({
        'khedma_appointments':
            '[{"serviceId":"passport-renewal","officeId":"cairo","day":"2027-01-05T00:00:00.000","timeSlot":"10:00","confirmationCode":"424242","cancelledAt":"2026-12-20T09:00:00.000"}]',
      });
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildSubject(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('مواعيدي'));
      await tester.pumpAndSettle();

      // The card stacks a title, three lines, a code, a chip and an action;
      // at double text size that is where an overflow shows up first.
      expect(tester.takeException(), isNull);
      expect(find.text('احجز هذا الموعد مرة أخرى'), findsOneWidget);
    });

    testWidgets('catalogue with category chips at 2x text scale', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildSubject(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(FilterChip), findsWidgets);
      // The chips must stay usable at a large text size: the first one still
      // takes a tap and the list behind it still renders.
      await tester.tap(find.byType(FilterChip).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
