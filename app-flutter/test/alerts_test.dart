import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter/models/models.dart';
import 'package:app_flutter/providers/providers.dart';
import 'package:app_flutter/screens/alerts_screen.dart';
import 'package:app_flutter/services/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.isAudioEnabled = false;
  });

  group('AlertsNotifier Unit Tests', () {
    test('initial state contains baseline alerts', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(alertsProvider);
      expect(state.alerts.isNotEmpty, isTrue);
      expect(state.levelFilter, 'All');
      expect(state.regionFilter, 'All India');
      expect(state.playingAlertId, isNull);
      expect(state.filteredAlerts.length, state.alerts.length);
    });

    test('filtering by severity level works correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(alertsProvider.notifier);
      notifier.setLevelFilter('Critical');

      var state = container.read(alertsProvider);
      expect(state.levelFilter, 'Critical');
      for (final alert in state.filteredAlerts) {
        expect(alert.level, RiskLevel.critical);
      }

      notifier.setLevelFilter('High');
      state = container.read(alertsProvider);
      expect(state.levelFilter, 'High');
      for (final alert in state.filteredAlerts) {
        expect(alert.level, RiskLevel.high);
      }
    });

    test('filtering by region works correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(alertsProvider.notifier);
      notifier.setRegionFilter('Western Himalayas');

      final state = container.read(alertsProvider);
      expect(state.regionFilter, 'Western Himalayas');
      for (final alert in state.filteredAlerts) {
        expect(alert.region, RegionZone.westernHimalayas);
      }
    });

    test('markAlertReviewed sets isReviewed flag to true', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(alertsProvider.notifier);
      final firstAlert = container.read(alertsProvider).alerts.first;

      await notifier.markAlertReviewed(firstAlert.id);

      final updated = container.read(alertsProvider).alerts.firstWhere(
            (a) => a.id == firstAlert.id,
          );
      expect(updated.isReviewed, isTrue);
    });

    test('toggleVoiceAlert activates playback and stopVoiceAlert cancels it', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(alertsProvider.notifier);
      final firstAlert = container.read(alertsProvider).alerts.first;

      await notifier.toggleVoiceAlert(
        alertId: firstAlert.id,
        speechText: 'Critical landslide warning test',
        languageCode: 'en',
      );

      expect(container.read(alertsProvider).playingAlertId, firstAlert.id);

      await notifier.stopVoiceAlert();
      expect(container.read(alertsProvider).playingAlertId, isNull);
    });
  });

  group('AlertsScreen Widget Tests', () {
    Widget createSubject({ProviderContainer? container}) {
      if (container != null) {
        return UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AlertsScreen(),
          ),
        );
      }
      return const ProviderScope(
        child: MaterialApp(
          home: AlertsScreen(),
        ),
      );
    }

    testWidgets('renders header, Indic Voice banner and alert cards',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      expect(find.text('NATIONAL EARLY WARNING BROADCAST'), findsOneWidget);
      expect(find.text('Pan-India Landslide Alerts & Warnings'), findsOneWidget);
      expect(find.text('INDIC VOICE ADVISORY GRID'), findsOneWidget);
      expect(find.text('Sarvam Bulbul:v3'), findsOneWidget);
      expect(find.text('Broadcast Priority Alert'), findsOneWidget);

      // Check card contents
      expect(find.text('Hazard Trigger Analysis:'), findsWidgets);
      expect(find.text('Recommended Mitigation Protocol:'), findsWidgets);
    });

    testWidgets('severity filter pills update active filter',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createSubject(container: container));
      await tester.pumpAndSettle();

      final criticalPill = find.widgetWithText(InkWell, 'Critical');
      expect(criticalPill, findsOneWidget);

      await tester.tap(criticalPill);
      await tester.pumpAndSettle();

      expect(container.read(alertsProvider).levelFilter, 'Critical');
    });

    testWidgets('tapping Mark Reviewed updates badge and hides button',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createSubject(container: container));
      await tester.pumpAndSettle();

      // Find first unreviewed alert
      final firstUnreviewed = container
          .read(alertsProvider)
          .alerts
          .firstWhere((a) => !a.isReviewed);

      final reviewBtn = find.byKey(Key('mark_reviewed_button_${firstUnreviewed.id}'));
      expect(reviewBtn, findsOneWidget);

      await tester.tap(reviewBtn);
      await tester.pumpAndSettle();

      // Button should now be gone, alert is reviewed
      expect(
        find.byKey(Key('mark_reviewed_button_${firstUnreviewed.id}')),
        findsNothing,
      );
      expect(container.read(alertsProvider).alerts.firstWhere((a) => a.id == firstUnreviewed.id).isReviewed, isTrue);
    });

    testWidgets('tapping Broadcast Priority Alert triggers voice playback',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createSubject(container: container));
      await tester.pumpAndSettle();

      final broadcastBtn = find.byKey(const Key('broadcast_priority_alert_button'));
      expect(broadcastBtn, findsOneWidget);

      await tester.tap(broadcastBtn);
      await tester.pump();

      expect(container.read(alertsProvider).playingAlertId, isNotNull);

      // Flush remaining timer to avoid pending timer exception
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('displays empty state when no alerts match filter',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Force empty list
      container.read(alertsProvider.notifier).setRegionFilter('North-East');
      container.read(alertsProvider.notifier).setLevelFilter('High');

      await tester.pumpWidget(createSubject(container: container));
      await tester.pumpAndSettle();

      expect(find.text('No Active Alerts'), findsOneWidget);
      expect(
        find.text('All sensor telemetry within safety thresholds for the selected filter.'),
        findsOneWidget,
      );
    });
  });

  group('SoundService Unit Tests', () {
    test('playEmergencyAlert and playSuccessChime execute without exception', () async {
      final service = SoundService();
      await service.playEmergencyAlert();
      await service.playSuccessChime();
      await service.stop();
      expect(true, isTrue);
    });
  });
}
