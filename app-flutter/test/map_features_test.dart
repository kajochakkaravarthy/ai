import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter/models/models.dart';
import 'package:app_flutter/providers/providers.dart';
import 'package:app_flutter/screens/risk_map_screen.dart';
import 'package:app_flutter/services/services.dart';
import 'package:app_flutter/widgets/risk_map_component.dart';
import 'package:app_flutter/widgets/street_view_modal.dart';
import 'mock_http_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.isAudioEnabled = false;
  });

  group('TerrainSlopeService Unit Tests', () {
    test('computes terrain-derived slope > 0 from DEM elevation stencil', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: {
          // center, north, south, east, west -> rising steeply to north & east
          'elevation': [1000.0, 1080.0, 960.0, 1060.0, 980.0],
        },
      );

      final service = TerrainSlopeService(dio: dio);
      final result = await service.fetchTerrainSlope(30.55, 79.56);

      expect(result.isAvailable, isTrue);
      expect(result.status, TerrainSlopeStatus.available);
      expect(result.slopeDegrees, isNotNull);
      expect(result.slopeDegrees!, greaterThan(20.0));
      expect(result.elevationMeters, equals(1000.0));
    });

    test('distinguishes real 0.0 degree flat terrain from unavailable slope', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: {
          'elevation': [125.0, 125.0, 125.0, 125.0, 125.0],
        },
      );

      final service = TerrainSlopeService(dio: dio);
      final result = await service.fetchTerrainSlope(26.85, 80.95);

      expect(result.isAvailable, isTrue);
      expect(result.status, TerrainSlopeStatus.available);
      expect(result.slopeDegrees, equals(0.0));
      expect(result.elevationMeters, equals(125.0));
    });

    test('returns unavailable (null slope) when point is outside DEM coverage', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: {
          'elevation': [null, null, null, null, null],
        },
      );

      final service = TerrainSlopeService(dio: dio);
      final result = await service.fetchTerrainSlope(10.0, 70.0);

      expect(result.isAvailable, isFalse);
      expect(result.status, TerrainSlopeStatus.unavailable);
      expect(result.slopeDegrees, isNull);
    });

    test('returns unavailable gracefully when slope service is offline', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: 'Offline',
        );
      });

      final service = TerrainSlopeService(dio: dio);
      final result = await service.fetchTerrainSlope(31.10, 77.17);

      expect(result.isAvailable, isFalse);
      expect(result.status, TerrainSlopeStatus.unavailable);
      expect(result.slopeDegrees, isNull);
      expect(result.errorMessage, contains('offline'));
    });

    test('decodes Terrarium RGB elevation accurately', () {
      // (128 * 256 + 0 + 0) - 32768 = 0.0 m
      expect(
        TerrainSlopeService.decodeTerrariumElevation(128, 0, 0),
        closeTo(0.0, 0.01),
      );
      // (131 * 256 + 232 + 0) - 32768 = 1000.0 m
      expect(
        TerrainSlopeService.decodeTerrariumElevation(131, 232, 0),
        closeTo(1000.0, 0.01),
      );
    });
  });

  group('StreetViewService Unit Tests', () {
    test('reports missingKey when neither API key nor proxy is configured', () async {
      final service = StreetViewService(apiKey: '', proxyBaseUrl: '');
      final meta = await service.checkAvailability(11.55, 76.13);

      expect(meta.status, StreetViewStatus.missingKey);
      expect(meta.isAvailable, isFalse);
    });

    test('parses OK metadata response and builds static panorama URL', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: {
          'status': 'OK',
          'pano_id': 'test_pano_123',
          'location': {'lat': 11.5541, 'lng': 76.1342},
          'date': '2025-11',
          'copyright': '© Google',
        },
      );

      final service = StreetViewService(
        dio: dio,
        apiKey: 'test_key_123',
        proxyBaseUrl: '',
      );
      final meta = await service.checkAvailability(11.5543, 76.1340);

      expect(meta.isAvailable, isTrue);
      expect(meta.panoId, equals('test_pano_123'));
      expect(meta.captureDate, equals('2025-11'));

      final url = service.buildStaticImageUrl(
        lat: 11.5541,
        lng: 76.1342,
        panoId: meta.panoId,
        heading: 405, // normalizes to 45
        pitch: 15,
        fov: 75,
      );
      expect(url, contains('pano=test_pano_123'));
      expect(url, contains('heading=45'));
      expect(url, contains('fov=75'));
    });

    test('handles ZERO_RESULTS gracefully as unavailable', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpAdapter.json(
        statusCode: 200,
        body: {'status': 'ZERO_RESULTS'},
      );

      final service = StreetViewService(
        dio: dio,
        apiKey: 'test_key_123',
        proxyBaseUrl: '',
      );
      final meta = await service.checkAvailability(30.55, 79.56);

      expect(meta.isAvailable, isFalse);
      expect(meta.status, StreetViewStatus.unavailable);
      expect(meta.message, contains('Street View unavailable here'));
    });

    test('routes through backend proxy when proxyBaseUrl is provided', () {
      final service = StreetViewService(
        apiKey: '',
        proxyBaseUrl: 'http://localhost:8787',
      );
      final url = service.buildStaticImageUrl(
        lat: 30.55,
        lng: 79.56,
        heading: 90,
      );
      expect(url, startsWith('http://localhost:8787/api/streetview/image'));
      expect(url, isNot(contains('key=')));
    });
  });

  group('RiskCalculator & MapNotifier Slope State Tests', () {
    test('RiskCalculator distinguishes unavailable (null) vs 0.0 flat slope', () {
      final unavailableRes = RiskCalculator.calculateLandslideRisk(
        rainfall24h: 60.0,
        soilMoisture: 70.0,
        slopeDegrees: null,
        elevationMeters: 500.0,
      );
      final slopeFactorUnavailable = unavailableRes.factors
          .firstWhere((f) => f.name == 'Topographic Slope Gradient');
      expect(slopeFactorUnavailable.impact, equals('Unavailable'));
      expect(slopeFactorUnavailable.details, contains('unavailable'));

      final flatRes = RiskCalculator.calculateLandslideRisk(
        rainfall24h: 60.0,
        soilMoisture: 70.0,
        slopeDegrees: 0.0,
        elevationMeters: 500.0,
      );
      final slopeFactorFlat = flatRes.factors
          .firstWhere((f) => f.name == 'Topographic Slope Gradient');
      expect(slopeFactorFlat.impact, equals('Low Impact'));
      expect(slopeFactorFlat.details, contains('0.0° flat terrain'));
    });

    test('Slope toggle stays independent of basemap and weather layer changes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapProvider.notifier);
      expect(container.read(mapProvider).isSlopeEnabled, isFalse);

      notifier.toggleSlopeLayer();
      expect(container.read(mapProvider).isSlopeEnabled, isTrue);

      notifier.setActiveBaseMap('street');
      expect(container.read(mapProvider).activeBaseMap, equals('street'));
      expect(container.read(mapProvider).isSlopeEnabled, isTrue);

      notifier.setActiveBaseMap('satellite');
      expect(container.read(mapProvider).activeBaseMap, equals('satellite'));
      expect(container.read(mapProvider).isSlopeEnabled, isTrue);

      notifier.setActiveWeatherLayer('wind');
      expect(container.read(mapProvider).activeWeatherLayer, equals('wind'));
      expect(container.read(mapProvider).isSlopeEnabled, isTrue);

      notifier.setActiveWeatherLayer('none');
      expect(container.read(mapProvider).isSlopeEnabled, isTrue);

      notifier.setSlopeEnabled(false);
      expect(container.read(mapProvider).isSlopeEnabled, isFalse);
      expect(container.read(mapProvider).activeBaseMap, equals('satellite'));
      expect(container.read(mapProvider).activeWeatherLayer, equals('none'));
    });

    test('inspectPoint uses terrain-derived slope and never fabricates fallback', () async {
      final offlineWeatherDio = Dio()
        ..httpClientAdapter = MockHttpAdapter((options) async {
          throw DioException(requestOptions: options);
        });
      final flatSlopeDio = Dio()
        ..httpClientAdapter = MockHttpAdapter.json(
          statusCode: 200,
          body: {'elevation': [200.0, 200.0, 200.0, 200.0, 200.0]},
        );

      final container = ProviderContainer(
        overrides: [
          mapProvider.overrideWith(
            () => MapNotifier(
              weatherService: WeatherService(dio: offlineWeatherDio, apiKey: ''),
              terrainSlopeService: TerrainSlopeService(dio: flatSlopeDio),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(mapProvider.notifier).inspectPoint(30.55, 79.56);
      final inspected = container.read(mapProvider).inspectedPoint!;

      expect(inspected.slopeStatus, TerrainSlopeStatus.available);
      expect(inspected.slopeDegrees, equals(0.0));
      expect(inspected.elevationMeters, equals(200.0));

      // Now verify offline DEM results in null slope (not 32.0 / 18.0 placeholder)
      final offlineSlopeDio = Dio()
        ..httpClientAdapter = MockHttpAdapter((options) async {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          );
        });

      final containerOffline = ProviderContainer(
        overrides: [
          mapProvider.overrideWith(
            () => MapNotifier(
              weatherService: WeatherService(dio: offlineWeatherDio, apiKey: ''),
              terrainSlopeService: TerrainSlopeService(dio: offlineSlopeDio),
            ),
          ),
        ],
      );
      addTearDown(containerOffline.dispose);

      await containerOffline
          .read(mapProvider.notifier)
          .inspectPoint(30.55, 79.56);
      final inspectedOffline =
          containerOffline.read(mapProvider).inspectedPoint!;
      expect(inspectedOffline.slopeStatus, TerrainSlopeStatus.unavailable);
      expect(inspectedOffline.slopeDegrees, isNull);
    });
  });

  group('Slope Overlay & Street View Widget Tests', () {
    testWidgets('Slope toggle displays legend and preserves basemap/weather state',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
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
            home: Scaffold(body: RiskMapComponent()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Slope'), findsOneWidget);
      expect(find.textContaining('SLOPE (°)'), findsNothing);

      await tester.tap(find.text('Slope'));
      await tester.pumpAndSettle();

      expect(container.read(mapProvider).isSlopeEnabled, isTrue);
      expect(find.textContaining('SLOPE (°)'), findsOneWidget);

      // Switch to Street basemap — Slope stays active
      await tester.tap(find.text('Street'));
      await tester.pumpAndSettle();
      expect(container.read(mapProvider).activeBaseMap, equals('street'));
      expect(container.read(mapProvider).isSlopeEnabled, isTrue);
      expect(find.textContaining('SLOPE (°)'), findsOneWidget);

      // Turn Slope off from legend
      await tester.tap(find.text('Off'));
      await tester.pumpAndSettle();
      expect(container.read(mapProvider).isSlopeEnabled, isFalse);
      expect(find.textContaining('SLOPE (°)'), findsNothing);
    });

    testWidgets('StreetViewModal shows unavailable message when ZERO_RESULTS',
        (WidgetTester tester) async {
      final dio = Dio()
        ..httpClientAdapter = MockHttpAdapter.json(
          statusCode: 200,
          body: {'status': 'ZERO_RESULTS'},
        );
      final svService = StreetViewService(
        dio: dio,
        apiKey: 'test_key',
        proxyBaseUrl: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StreetViewModal(
              lat: 30.5526,
              lng: 79.5630,
              title: 'Joshimath Sector',
              subtitle: 'Uttarakhand',
              service: svService,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Street View unavailable here'), findsOneWidget);
      expect(find.textContaining('30.55260°N, 79.56300°E'), findsOneWidget);
      expect(find.text('Return to Map'), findsOneWidget);
    });

    testWidgets('RiskMapScreen station drawer exposes Street View and Unavailable slope',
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
            home: Scaffold(body: RiskMapScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const customNoSlope = LocationData(
        id: 'CUSTOM-1',
        name: 'Off-Grid Ridge',
        state: 'Himachal Pradesh',
        region: RegionZone.westernHimalayas,
        lat: 31.50,
        lng: 77.50,
        riskScore: 42,
        riskLevel: RiskLevel.moderate,
        rainfall24h: 30.0,
        soilMoisture: 55.0,
        slope: null,
        elevation: 1800.0,
        historicalIncidents: 2,
        nearbyRoads: 1,
        lastUpdated: 'Terrain Pinpoint',
        roadStatus: 'Open',
      );
      container.read(mapProvider.notifier).selectLocation(customNoSlope);
      await tester.pumpAndSettle();

      expect(find.text('Open Street View Panorama'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
    });
  });
}
