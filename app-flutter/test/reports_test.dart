import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter/models/models.dart';
import 'package:app_flutter/providers/providers.dart';
import 'package:app_flutter/screens/reports_screen.dart';
import 'package:app_flutter/widgets/report_modal.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ReportsNotifier Unit Tests', () {
    test('initial state contains mock reports', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(reportsProvider);
      expect(state.reports.isNotEmpty, isTrue);
      expect(state.filterType, 'All');
      expect(state.filterRegion, 'All India');
      expect(state.isOffline, isFalse);
      expect(state.pendingSyncCount, 0);
      expect(state.filteredReports.length, state.reports.length);
    });

    test('filtering by hazard type works correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(reportsProvider.notifier);
      notifier.setFilterType('Landslide');

      final state = container.read(reportsProvider);
      expect(state.filterType, 'Landslide');
      for (final report in state.filteredReports) {
        expect(
          report.type.toLowerCase() == 'landslide' ||
              report.severity.toLowerCase() == 'landslide',
          isTrue,
        );
      }

      notifier.setFilterType('Critical');
      final critState = container.read(reportsProvider);
      for (final report in critState.filteredReports) {
        expect(
          report.severity.toLowerCase() == 'critical' ||
              report.type.toLowerCase() == 'critical',
          isTrue,
        );
      }
    });

    test('filtering by region works correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(reportsProvider.notifier);
      notifier.setFilterRegion('Western Himalayas');

      final state = container.read(reportsProvider);
      expect(state.filterRegion, 'Western Himalayas');
      for (final report in state.filteredReports) {
        expect(report.region.label, 'Western Himalayas');
      }
    });

    test('addReport in online mode adds verified report', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(reportsProvider.notifier);
      final initialCount = container.read(reportsProvider).reports.length;

      final report = await notifier.addReport(
        type: 'Rockfall',
        location: 'Kullu Valley Pass',
        stateName: 'Himachal Pradesh',
        region: RegionZone.westernHimalayas,
        severity: 'High',
        reportedBy: 'Inspector Test',
        coordinates: '31.9579, 77.1095',
      );

      final state = container.read(reportsProvider);
      expect(state.reports.length, initialCount + 1);
      expect(state.reports.first.id, report.id);
      expect(report.status, 'Verified');
      expect(report.location, 'Kullu Valley Pass');
      expect(state.pendingSyncCount, 0);
    });

    test('addReport in offline mode adds pending report and syncs later', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(reportsProvider.notifier);
      notifier.toggleOffline(true);
      expect(container.read(reportsProvider).isOffline, isTrue);

      final report = await notifier.addReport(
        type: 'Slope Crack',
        location: 'Munnar Ghat Road',
        stateName: 'Kerala',
        region: RegionZone.westernGhats,
        severity: 'Medium',
        reportedBy: 'Field Officer',
      );

      var state = container.read(reportsProvider);
      expect(report.status, 'Pending');
      expect(state.pendingSyncCount, 1);

      // Now sync offline queue
      await notifier.syncOfflineQueue();
      state = container.read(reportsProvider);
      expect(state.pendingSyncCount, 0);
      expect(state.isOffline, isFalse);
      expect(state.reports.first.status, 'Verified');
    });

    test('generateCsv formats reports into comma-separated text', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final csv = container.read(reportsProvider.notifier).generateCsv();
      expect(csv.contains('Report ID,Location,Region,State'), isTrue);
      expect(csv.contains('Hazard Type,Severity,Reporter,Time'), isTrue);
      expect(csv.contains('NDRF Status,GPS Coordinates'), isTrue);
    });
  });

  group('ReportsScreen Widget Tests', () {
    Widget createSubject() {
      return const ProviderScope(
        child: MaterialApp(
          home: ReportsScreen(),
        ),
      );
    }

    testWidgets('renders header, action buttons and data table',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      expect(find.text('Pan-India Field Incident Reports'), findsOneWidget);
      expect(find.text('Export Reports (CSV)'), findsOneWidget);
      expect(find.text('Generate NDMA Brief'), findsOneWidget);
      expect(find.text('File New Field Report'), findsOneWidget);

      // Check table column labels
      expect(find.text('REPORT ID'), findsOneWidget);
      expect(find.text('LOCATION & SECTOR'), findsOneWidget);
      expect(find.text('HAZARD TYPE'), findsOneWidget);
      expect(find.text('SEVERITY'), findsOneWidget);
    });

    testWidgets('filter pills update active filter and change table rows',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      // Find Rockfall filter pill specifically
      final rockfallPill = find.widgetWithText(InkWell, 'Rockfall');
      expect(rockfallPill, findsOneWidget);

      await tester.tap(rockfallPill);
      await tester.pumpAndSettle();

      // Verify that filter changed and filtered results are shown
      expect(find.text('Ramban, NH-44 Panthyal Chute'), findsOneWidget);
      expect(find.text('Wayanad, Meppadi-Chooralmala Bridge Point'), findsNothing);
    });

    testWidgets('export CSV button shows floating confirmation snackbar',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      final exportBtn = find.text('Export Reports (CSV)');
      expect(exportBtn, findsOneWidget);

      await tester.tap(exportBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('Incident Records CSV copied to clipboard and ready for export!'),
        findsOneWidget,
      );
    });

    testWidgets('Generate NDMA Brief button opens brief modal and can be dismissed',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      final briefBtn = find.text('Generate NDMA Brief');
      expect(briefBtn, findsOneWidget);

      await tester.tap(briefBtn);
      await tester.pumpAndSettle();

      // Modal is visible
      expect(find.text('National Disaster Management Authority (NDMA)'), findsOneWidget);
      expect(find.text('OPERATIONAL SITUATION REPORT: LEVEL-3 HAZARD ADVISORY'), findsOneWidget);
      expect(find.text('TOTAL FILTERED REPORTS'), findsOneWidget);
      expect(find.text('CRITICAL INCIDENTS'), findsOneWidget);
      expect(find.text('NDRF VERIFIED'), findsOneWidget);

      // Close modal
      final closeIcon = find.byIcon(LucideIcons.x);
      expect(closeIcon, findsOneWidget);

      await tester.tap(closeIcon);
      await tester.pumpAndSettle();

      expect(find.text('OPERATIONAL SITUATION REPORT: LEVEL-3 HAZARD ADVISORY'), findsNothing);
    });
  });

  group('ReportModal Widget Tests', () {
    Widget createModalSubject() {
      return const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: ReportModal(),
            ),
          ),
        ),
      );
    }

    testWidgets('renders all form input fields', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createModalSubject());
      await tester.pumpAndSettle();

      expect(find.text('Submit Field Landslide Report'), findsOneWidget);
      expect(find.text('Hazard Event Type'), findsOneWidget);
      expect(find.text('Severity Level'), findsOneWidget);
      expect(find.text('Geographic Region'), findsOneWidget);
      expect(find.text('State / UT'), findsOneWidget);
      expect(find.text('Location / Corridor Name'), findsOneWidget);
      expect(find.text('GPS Coordinates (Latitude, Longitude)'), findsOneWidget);
      expect(find.text('Auto-Detect My GPS'), findsOneWidget);
      expect(find.text('Submit Incident Report to Central Command'), findsOneWidget);
    });

    testWidgets('auto-detect GPS button populates coordinates and location',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createModalSubject());
      await tester.pumpAndSettle();

      final gpsBtn = find.text('Auto-Detect My GPS');
      expect(gpsBtn, findsOneWidget);

      await tester.tap(gpsBtn);
      await tester.pump(); // starts timer
      await tester.pump(const Duration(milliseconds: 600)); // completes geolocating
      await tester.pumpAndSettle();

      expect(find.text('30.5526, 79.5630'), findsOneWidget);
      expect(find.text('Joshimath, Uttarakhand'), findsOneWidget);
    });

    testWidgets('form validation blocks submit when location is empty',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createModalSubject());
      await tester.pumpAndSettle();

      final submitBtn = find.text('Submit Incident Report to Central Command');
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Please specify the hazard location'), findsOneWidget);
    });

    testWidgets('submitting populated form dispatches report and shows success view',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createModalSubject());
      await tester.pumpAndSettle();

      // Enter location
      final locationField = find.byKey(const Key('report_location_input'));
      expect(locationField, findsOneWidget);
      await tester.enterText(locationField, 'Rishikesh-Badrinath NH-58');
      await tester.pumpAndSettle();

      final submitBtn = find.text('Submit Incident Report to Central Command');
      await tester.tap(submitBtn);
      await tester.pump(); // triggers isSubmitting

      // Advance 700ms to allow Future.delayed(600ms) to complete and setState(_submitted = true)
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Incident Report Successfully Logged'), findsOneWidget);
      expect(
        find.text('Transmitted to National Disaster Management Authority (NDMA) & state SDRF headquarters.'),
        findsOneWidget,
      );

      // Settle any remaining timers/transitions
      await tester.pump(const Duration(milliseconds: 2000));
      await tester.pumpAndSettle();
    });
  });
}
