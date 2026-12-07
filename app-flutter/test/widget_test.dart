import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('BharatLensApp boots and renders Officer Authentication Terminal',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const ProviderScope(child: BharatLensApp()));
    await tester.pumpAndSettle();

    expect(find.text('BHARAT-LENS'), findsOneWidget);
    expect(find.text('Officer Authentication Terminal'), findsOneWidget);
    expect(find.text('CRITICAL NDMA ALERT'), findsOneWidget);
    expect(find.text('SELECT AUTHORIZED OFFICER ROLE PRESET'), findsOneWidget);
  });
}
