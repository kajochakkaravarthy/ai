import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter/providers/providers.dart';
import 'package:app_flutter/screens/ai_prediction_screen.dart';
import 'package:app_flutter/services/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.isAudioEnabled = false;
  });

  group('PredictionNotifier Unit Tests', () {
    test('initial state matches Pan-India baseline and mock data', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(predictionProvider);
      expect(state.formData.location, 'Wayanad, Kerala');
      expect(state.formData.rainfall, 165.0);
      expect(state.formData.soilMoisture, 84.0);
      expect(state.formData.slope, 41.0);
      expect(state.formData.elevation, 780.0);
      expect(state.formData.history, 18);
      expect(state.formData.forecast, 45.0);
      expect(state.prediction, isNull);
      expect(state.isPredicting, isFalse);
      expect(state.isFetchingWeather, isFalse);
      expect(state.isSaved, isFalse);
      expect(state.savedPredictions.length, 2);
      expect(state.savedPredictions[0].id, 'PRED-INIT-001');
      expect(state.savedPredictions[1].id, 'PRED-INIT-002');
    });

    test('updating individual form parameters reflects in state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(predictionProvider.notifier);
      notifier.updateLocation('Munnar, Kerala');
      notifier.updateRainfall(220.0);
      notifier.updateForecast(75.0);
      notifier.updateSoilMoisture(92.0);
      notifier.updateSlope(48.0);
      notifier.updateElevation(1600.0);
      notifier.updateHistory(12);

      final state = container.read(predictionProvider);
      expect(state.formData.location, 'Munnar, Kerala');
      expect(state.formData.rainfall, 220.0);
      expect(state.formData.forecast, 75.0);
      expect(state.formData.soilMoisture, 92.0);
      expect(state.formData.slope, 48.0);
      expect(state.formData.elevation, 1600.0);
      expect(state.formData.history, 12);
    });

    test('selecting preset updates geomorphic values', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(predictionProvider.notifier);
      final joshimath = kPanIndiaPresets.firstWhere((p) => p.name.contains('Joshimath'));
      notifier.selectPreset(joshimath);

      final state = container.read(predictionProvider);
      expect(state.formData.location, joshimath.name);
      expect(state.formData.slope, joshimath.slope);
      expect(state.formData.elevation, joshimath.elevation);
      expect(state.formData.history, joshimath.history);
    });

    test('executing prediction calculates heuristic landslide risk', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(predictionProvider.notifier);
      await notifier.executePrediction(delay: Duration.zero);

      final state = container.read(predictionProvider);
      expect(state.prediction, isNotNull);
      expect(state.prediction!.score, greaterThan(0));
      expect(state.prediction!.level, isNotNull);
      expect(state.prediction!.factors.length, greaterThanOrEqualTo(4));
      expect(state.prediction!.advisory, isNotEmpty);
      expect(state.assessmentDate, isNotEmpty);
      expect(state.isPredicting, isFalse);
    });

    test('saving and deleting assessment history works with persistence', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(predictionProvider.notifier);
      await notifier.executePrediction(delay: Duration.zero);
      await notifier.saveAssessment();

      var state = container.read(predictionProvider);
      expect(state.isSaved, isTrue);
      expect(state.savedPredictions.length, 3);
      final newId = state.savedPredictions.first.id;
      expect(newId.startsWith('PRED-'), isTrue);

      await notifier.deleteAssessment(newId);
      state = container.read(predictionProvider);
      expect(state.savedPredictions.length, 2);
      expect(state.savedPredictions.any((p) => p.id == newId), isFalse);
    });

    test('loading saved assessment sets form values and recomputes prediction', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(predictionProvider.notifier);
      final initialRecord = container.read(predictionProvider).savedPredictions[1]; // Joshimath
      notifier.loadSavedAssessment(initialRecord);

      final state = container.read(predictionProvider);
      expect(state.formData.location, initialRecord.location);
      expect(state.formData.rainfall, initialRecord.rainfall);
      expect(state.formData.soilMoisture, initialRecord.soilMoisture);
      expect(state.formData.slope, initialRecord.slope);
      expect(state.formData.elevation, initialRecord.elevation);
      expect(state.prediction, isNotNull);
    });
  });

  group('AiPredictionScreen Widget Tests', () {
    Widget buildTestScreen(ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: AiPredictionScreen(),
        ),
      );
    }

    testWidgets('renders header, preset chips, and input form', (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTestScreen(container));
      await tester.pumpAndSettle();

      expect(find.text('Pan-India AI Landslide Risk Prediction'), findsOneWidget);
      expect(find.text('NEURAL RISK INFERENCE ENGINE'), findsOneWidget);
      expect(find.text('Environmental & Geotechnical Inputs'), findsOneWidget);
      expect(find.text('Inference Engine Ready'), findsOneWidget);

      // Verify preset chips exist
      expect(find.text('Wayanad'), findsOneWidget);
      expect(find.text('Joshimath'), findsOneWidget);
      expect(find.text('Shimla'), findsOneWidget);
    });

    testWidgets('tapping preset chip updates district name in text field', (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTestScreen(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Joshimath'));
      await tester.pumpAndSettle();

      final state = container.read(predictionProvider);
      expect(state.formData.location, contains('Joshimath'));
    });

    testWidgets('running analysis displays probability score and factor breakdown', (tester) async {
      tester.view.physicalSize = const Size(1280, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTestScreen(container));
      await tester.pumpAndSettle();

      // Trigger prediction directly on notifier without delay to avoid pending timer
      await container.read(predictionProvider.notifier).executePrediction(delay: Duration.zero);
      await tester.pumpAndSettle();

      expect(find.text('CONTRIBUTING GEOTECHNICAL FACTORS'), findsOneWidget);
      expect(find.text('NDMA Emergency Advisory:'), findsOneWidget);
      expect(find.text('Save Assessment'), findsOneWidget);
      expect(find.text('Export Brief'), findsOneWidget);
      expect(find.text('File Rapid Incident Report'), findsOneWidget);
    });

    testWidgets('saving assessment shows confirmation in button and updates table', (tester) async {
      tester.view.physicalSize = const Size(1280, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTestScreen(container));
      await tester.pumpAndSettle();

      await container.read(predictionProvider.notifier).executePrediction(delay: Duration.zero);
      await tester.pumpAndSettle();

      final saveBtn = find.text('Save Assessment');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();

      // Tap Save Assessment button
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Saved to History ✓'), findsOneWidget);
      expect(find.text('3 Records In Local Database'), findsOneWidget);
    });

    testWidgets('exporting brief displays printable assessment brief modal', (tester) async {
      tester.view.physicalSize = const Size(1280, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTestScreen(container));
      await tester.pumpAndSettle();

      await container.read(predictionProvider.notifier).executePrediction(delay: Duration.zero);
      await tester.pumpAndSettle();

      final exportBtn = find.text('Export Brief');
      await tester.ensureVisible(exportBtn);
      await tester.pumpAndSettle();

      await tester.tap(exportBtn);
      await tester.pumpAndSettle();

      expect(find.text('Official Hazard Assessment Brief'), findsOneWidget);
      expect(find.text('Print / Save PDF'), findsOneWidget);
      expect(find.text('NDMA Operational Protocol:'), findsOneWidget);
      expect(
        find.text('Issued by BHARAT-LENS AI Inference Engine • GSI Reference Standard'),
        findsOneWidget,
      );
    });
  });
}
