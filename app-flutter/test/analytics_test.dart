import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_flutter/models/models.dart';
import 'package:app_flutter/providers/providers.dart';
import 'package:app_flutter/screens/analytics_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnalyticsNotifier Unit Tests', () {
    test('initial state contains baseline datasets and metrics', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(analyticsProvider);
      expect(state.selectedRegion, 'All India');
      expect(state.locations.isNotEmpty, isTrue);
      expect(state.stateHazardData.length, 9);
      expect(state.seasonalDynamics.length, 12);

      expect(state.filteredLocations.length, state.locations.length);
      expect(state.rainfallVsRisk.isNotEmpty, isTrue);
      expect(state.topCriticalHotspots.length, 5);
      expect(state.highestRiskLocation, isNotNull);
      expect(state.averageRiskScore, greaterThan(0));
      expect(state.meanSoilSaturation, greaterThan(0));
    });

    test('setSelectedRegion filters locations and charts accordingly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(analyticsProvider.notifier);
      notifier.setSelectedRegion('Western Himalayas');

      var state = container.read(analyticsProvider);
      expect(state.selectedRegion, 'Western Himalayas');
      for (final loc in state.filteredLocations) {
        expect(loc.region, RegionZone.westernHimalayas);
      }
      for (final spot in state.topCriticalHotspots) {
        expect(spot.region, RegionZone.westernHimalayas);
      }

      notifier.setSelectedRegion('Western Ghats');
      state = container.read(analyticsProvider);
      expect(state.selectedRegion, 'Western Ghats');
      for (final loc in state.filteredLocations) {
        expect(loc.region, RegionZone.westernGhats);
      }
    });

    test('KPI metrics reflect regional dataset accurately', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(analyticsProvider);
      final highest = state.highestRiskLocation;
      expect(highest, isNotNull);
      expect(highest!.riskScore, greaterThanOrEqualTo(80));

      final blocked = state.blockedCorridorsCount;
      expect(blocked, greaterThanOrEqualTo(0));
    });
  });

  group('AnalyticsScreen Widget Tests', () {
    Widget createSubject({ProviderContainer? container}) {
      if (container != null) {
        return UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AnalyticsScreen(),
          ),
        );
      }
      return const ProviderScope(
        child: MaterialApp(
          home: AnalyticsScreen(),
        ),
      );
    }

    testWidgets('renders all section headers, KPI cards, and charts',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      // Header and badge
      expect(find.text('NATIONAL GEOMORPHIC ANALYTICS'), findsOneWidget);
      expect(find.text('Pan-India Landslide Analytics & Trends'), findsOneWidget);

      // KPI summary cards
      expect(find.text('PEAK HAZARD SECTOR'), findsOneWidget);
      expect(find.text('CRITICAL HIGHWAYS BLOCKED'), findsOneWidget);
      expect(find.text('MEAN SOIL SATURATION'), findsOneWidget);
      expect(find.text('REGIONAL RISK INDEX'), findsOneWidget);

      // Chart 1: Rainfall vs Susceptibility
      expect(find.text('Rainfall (24h) vs Landslide Susceptibility'), findsOneWidget);
      expect(find.text('24h Rainfall (mm)'), findsOneWidget);
      expect(find.text('Risk Score (%)'), findsOneWidget);

      // Chart 2: State Landslide Hazard Ranking
      expect(find.text('State Landslide Hazard Ranking'), findsOneWidget);
      expect(find.text('Kerala'), findsWidgets);
      expect(find.text('Uttarakhand'), findsOneWidget);

      // Chart 3: Seasonal incidence area chart
      expect(find.text('Monsoon Seasonal Incidence Curves (India)'), findsOneWidget);
      expect(find.text('Western Ghats'), findsWidgets);
      expect(find.text('Western Himalayas'), findsWidgets);
      expect(find.text('North-East'), findsWidgets);

      // Card 4: Critical Hill Hotspots
      expect(find.text('Critical Hill Hotspots'), findsOneWidget);
      expect(find.text('Critical Highway Intercepts:'), findsOneWidget);
      expect(find.text('NH-44, NH-07, NH-10, NH-66'), findsOneWidget);
    });

    testWidgets('tapping regional filter button updates state',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createSubject(container: container));
      await tester.pumpAndSettle();

      final himalayasFilter = find.byKey(const Key('region_filter_Western Himalayas'));
      expect(himalayasFilter, findsOneWidget);

      await tester.tap(himalayasFilter);
      await tester.pumpAndSettle();

      expect(container.read(analyticsProvider).selectedRegion, 'Western Himalayas');
    });
  });
}
