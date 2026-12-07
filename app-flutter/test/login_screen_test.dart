import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter/screens/login_screen.dart';
import 'package:app_flutter/providers/providers.dart';
import 'package:app_flutter/services/mock_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createSubject({bool initialSwitchMode = false}) {
    return ProviderScope(
      child: MaterialApp(
        home: LoginScreen(initialSwitchMode: initialSwitchMode),
      ),
    );
  }

  testWidgets('LoginScreen renders unauthenticated portal elements',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createSubject());
    await tester.pumpAndSettle();

    // Marquee and header
    expect(find.text('CRITICAL NDMA ALERT'), findsOneWidget);
    expect(find.text('BHARAT-LENS'), findsOneWidget);
    expect(find.text('NATIONAL DISASTER SYSTEM'), findsOneWidget);
    expect(find.text('Satellites Online'), findsOneWidget);

    // Left column
    expect(find.text('Disaster Command & Intelligence Operations Portal'), findsOneWidget);
    expect(find.text('ACTIVE MISSION TELEMETRY'), findsOneWidget);
    expect(find.text('Citizen Fast Field Reporting Bypass'), findsOneWidget);

    // Right column
    expect(find.text('Officer Authentication Terminal'), findsOneWidget);
    expect(find.text('SELECT AUTHORIZED OFFICER ROLE PRESET'), findsOneWidget);
    expect(find.text('Authenticate & Enter Command Center'), findsOneWidget);
    expect(find.text('Sign in with Jan Parichay / MeriPehchaan (GOI SSO)'), findsOneWidget);
  });

  testWidgets('Toggling 2FA switch reveals OTP input field',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createSubject());
    await tester.pumpAndSettle();

    expect(find.text('Demo OTP: 849201'), findsNothing);

    // Find 2FA Switch
    final switchFinder = find.byType(Switch);
    expect(switchFinder, findsOneWidget);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    expect(find.text('Demo OTP: 849201'), findsOneWidget);
    expect(find.text('Enter 6-digit Disaster Token:'), findsOneWidget);
  });

  testWidgets('Tapping help icon displays Officer Access Support dialog',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createSubject());
    await tester.pumpAndSettle();

    final helpButtonFinder = find.byTooltip('Security clearance assistance');
    expect(helpButtonFinder, findsOneWidget);

    await tester.tap(helpButtonFinder);
    await tester.pumpAndSettle();

    expect(find.text('Officer Access Support & Recovery'), findsOneWidget);
    expect(find.text('National Emergency Operations:'), findsOneWidget);
    expect(find.text('Toll Free: 1070 / 1078'), findsOneWidget);

    // Tap Understood button to dismiss
    await tester.tap(find.text('Understood'));
    await tester.pumpAndSettle();

    expect(find.text('Officer Access Support & Recovery'), findsNothing);
  });

  testWidgets('Authenticated state displays Officer Dossier Card',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(authProvider.notifier).login(MockData.presetUsers['gsi']!);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ACTIVE COMMAND TERMINAL SESSION'), findsOneWidget);
    expect(find.text('Terminal Operational & Authorized'), findsOneWidget);
    expect(find.text('Dr. Rajeshwar Sharma'), findsOneWidget);
    expect(find.text('GSI-GEO-441'), findsOneWidget);
    expect(find.text('Enter National Command Dashboard'), findsOneWidget);
    expect(find.text('Switch Officer Role'), findsOneWidget);
  });
}
