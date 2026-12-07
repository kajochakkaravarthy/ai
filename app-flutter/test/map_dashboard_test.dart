import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter/models/models.dart';
import 'package:app_flutter/providers/providers.dart';
import 'package:app_flutter/screens/dashboard_screen.dart';
import 'package:app_flutter/screens/risk_map_screen.dart';
import 'package:app_flutter/services/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.isAudioEnabled = false;
  });

  group('DashboardNotifier Unit Tests', () {
    test('initial state matches Pan-India baseline and mock stations', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(dashboardProvider);
      expect(state.selectedRegion, 'All India');
      expect(state.activeSpotlight.name, 'Wayanad, Kerala');
      expect(state.activeLocations.length, MockData.riskLocations.length);
      expect(state.highRiskCount, greaterThan(0));
      expect(state.criticalCount, greaterThan(0));
      expect(state.isLoadingWeather, isFalse);
    });

    test('setting region filters active locations correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(dashboardProvider.notifier);
      notifier.setSelectedRegion('Western Ghats');

      var state = container.read(dashboardProvider);
      expect(state.selectedRegion, 'Western Ghats');
      for (final loc in state.activeLocations) {
        expect(loc.region.label, 'Western Ghats');
      }

      notifier.setSelectedRegion('All India');
      state = container.read(dashboardProvider);
      expect(state.selectedRegion, 'All India');
      expect(state.activeLocations.length, MockData.riskLocations.length);
    });

    test('setting active spotlight updates target station', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(dashboardProvider.notifier);
      final target = kSpotlightStations[1]; // Joshimath
      notifier.setActiveSpotlight(target);

      final state = container.read(dashboardProvider);
      expect(state.activeSpotlight.name, target.name);
    });

    test('refreshSpotlightWeather runs without throwing', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(dashboardProvider.notifier);
      await expectLater(notifier.refreshSpotlightWeather(), completes);
    });
  });

  group('MapNotifier Unit Tests', () {
    test('initial state has default satellite style and unfiltered locations', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(mapProvider);
      expect(state.regionFilter, 'All India');
      expect(state.riskFilter, 'All');
      expect(state.activeBaseMap, 'satellite');
      expect(state.activeWeatherLayer, 'imd');
      expect(state.filteredLocations.length, MockData.riskLocations.length);
      expect(state.inspectedPoint, isNull);
      expect(state.pinpointLocation, isNull);
      expect(state.selectedLocation, isNull);
    });

    test('region and risk filter together correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapProvider.notifier);
      notifier.setRegionFilter('Western Himalayas');
      notifier.setRiskFilter('Critical');

      var state = container.read(mapProvider);
      expect(state.regionFilter, 'Western Himalayas');
      expect(state.riskFilter, 'Critical');
      for (final loc in state.filteredLocations) {
        expect(loc.region.label, 'Western Himalayas');
        expect(loc.riskLevel.label, 'Critical');
      }

      notifier.setRiskFilter('All');
      notifier.setRegionFilter('All India');
      state = container.read(mapProvider);
      expect(state.filteredLocations.length, MockData.riskLocations.length);
    });

    test('base map and weather layer switching work as expected', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapProvider.notifier);
      notifier.setActiveBaseMap('topo');
      expect(container.read(mapProvider).activeBaseMap, 'topo');

      notifier.setActiveBaseMap('street');
      expect(container.read(mapProvider).activeBaseMap, 'street');

      notifier.setActiveWeatherLayer('none');
      expect(container.read(mapProvider).activeWeatherLayer, 'none');

      notifier.setActiveWeatherLayer('imd');
      expect(container.read(mapProvider).activeWeatherLayer, 'imd');
    });

    test('selection, search pinpoint, and slope point inspection work', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapProvider.notifier);
      final sample = MockData.riskLocations.first;

      // Selection
      await notifier.selectLocation(sample);
      expect(container.read(mapProvider).selectedLocation?.id, sample.id);

      notifier.clearSelectedLocation();
      expect(container.read(mapProvider).selectedLocation, isNull);

      // Pinpoint via search result
      const searchItem = SearchLocationResult(
        id: 'loc_custom',
        title: 'Munnar Hilltop',
        subtitle: 'Idukki, Kerala',
        lat: 10.0889,
        lng: 77.0595,
        isMonitoredStation: false,
        source: 'osm_geocoder',
      );
      await notifier.selectSearchResult(searchItem);
      expect(container.read(mapProvider).pinpointLocation, isNotNull);
      expect(container.read(mapProvider).pinpointLocation!.title, 'Munnar Hilltop');

      notifier.clearPinpoint();
      expect(container.read(mapProvider).pinpointLocation, isNull);

      // Point inspection
      await notifier.inspectPoint(30.145, 79.231);
      final inspected = container.read(mapProvider).inspectedPoint;
      expect(inspected, isNotNull);
      expect(inspected!.lat, closeTo(30.145, 0.001));
      expect(inspected.risk?.score, isNotNull);

      notifier.clearInspectedPoint();
      expect(container.read(mapProvider).inspectedPoint, isNull);
    });
  });

  group('DashboardScreen Widget Tests', () {
    testWidgets('renders KPI cards, filter pills, map and weather feed',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: DashboardScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Early Warning banner & KPI metrics
      expect(find.textContaining('NATIONAL LANDSLIDE EARLY WARNING'), findsOneWidget);
      expect(find.text('CRITICAL & HIGH RISK'), findsOneWidget);
      expect(find.text('ACTIVE ALERTS'), findsOneWidget);
      expect(find.text('FIELD INCIDENTS'), findsOneWidget);
      expect(find.text('BLOCKED CORRIDORS'), findsOneWidget);
      expect(find.text('MONITORED STATIONS'), findsOneWidget);

      // Region Filter pills
      expect(find.textContaining('All India'), findsWidgets);
      expect(find.textContaining('Western Himalayas'), findsWidgets);
      expect(find.textContaining('Western Ghats'), findsWidgets);

      // Live Weather section
      expect(find.textContaining('Live Weather Feed'), findsOneWidget);
      expect(find.text('Wayanad'), findsWidgets);

      // Early Warning feed section
      expect(find.text('Critical Warning Feed'), findsOneWidget);

      // Tap on a region pill
      await tester.tap(find.textContaining('Western Ghats').first);
      await tester.pumpAndSettle();
    });
  });

  group('RiskMapScreen Widget Tests', () {
    testWidgets('renders search bar, risk filters, and inspection drawer on selection',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: RiskMapScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify search bar and filter chips
      expect(find.textContaining('Search location'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Critical'), findsWidgets);
      expect(find.text('High'), findsWidgets);
      expect(find.text('Moderate'), findsWidgets);
      expect(find.text('Low'), findsWidgets);

      // Select a location in the map provider to open the geotechnical station drawer
      final sample = MockData.riskLocations.first;
      container.read(mapProvider.notifier).selectLocation(sample);
      await tester.pumpAndSettle();

      // Drawer should now be visible with station details
      expect(find.textContaining('LANDSLIDE SUSCEPTIBILITY'), findsOneWidget);
      expect(find.text(sample.name), findsWidgets);
      expect(find.textContaining('Slope Gradient Angle'), findsOneWidget);
      expect(find.textContaining('Soil Pore-Water Saturation'), findsOneWidget);
      expect(find.textContaining('Transit Status'), findsOneWidget);
    });
  });
}
