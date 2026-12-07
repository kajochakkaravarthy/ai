import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter/providers/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthNotifier & AuthState', () {
    test('initial state is unauthenticated and has no user', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.currentUser, null);
      expect(state.isLoading, false);
      expect(state.isSwitchingProfile, false);
    });

    test('quickLogin sets preset user and authenticates', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);
      final success = await notifier.quickLogin('gsi');

      final state = container.read(authProvider);
      expect(success, true);
      expect(state.isAuthenticated, true);
      expect(state.currentUser, isNotNull);
      expect(state.currentUser!.badgeId, 'GSI-GEO-441');
      expect(state.currentUser!.role, 'GSI Geoscientist');
      expect(state.successMessage, contains('Dr. Rajeshwar Sharma'));
    });

    test('ssoLogin simulates MeriPehchaan SSO authentication', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);
      final success = await notifier.ssoLogin('ndma');

      final state = container.read(authProvider);
      expect(success, true);
      expect(state.isAuthenticated, true);
      expect(state.currentUser!.badgeId, 'NDMA-HQ-092');
      expect(state.currentUser!.role, 'NDMA Officer');
      expect(state.successMessage, contains('Jan Parichay SSO Verified'));
    });

    test('loginWithCredentials validates empty inputs', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);

      // Empty email
      final res1 = await notifier.loginWithCredentials(
        emailOrBadge: '',
        password: 'secret',
        enable2FA: false,
        otpCode: '123456',
        rememberMe: true,
        fallbackPresetKey: 'gsi',
      );
      expect(res1, false);
      expect(container.read(authProvider).errorMessage, contains('Official Email'));

      // Empty password
      final res2 = await notifier.loginWithCredentials(
        emailOrBadge: 'test@gov.in',
        password: '',
        enable2FA: false,
        otpCode: '123456',
        rememberMe: true,
        fallbackPresetKey: 'gsi',
      );
      expect(res2, false);
      expect(container.read(authProvider).errorMessage, contains('Passcode'));

      // Invalid 2FA OTP
      final res3 = await notifier.loginWithCredentials(
        emailOrBadge: 'test@gov.in',
        password: 'secret',
        enable2FA: true,
        otpCode: '123',
        rememberMe: true,
        fallbackPresetKey: 'gsi',
      );
      expect(res3, false);
      expect(container.read(authProvider).errorMessage, contains('6-digit 2FA Security Token'));
    });

    test('loginWithCredentials succeeds with valid inputs', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);
      final success = await notifier.loginWithCredentials(
        emailOrBadge: 'd.rathore@sdrf.uk.gov.in',
        password: 'validPassword123',
        enable2FA: true,
        otpCode: '849201',
        rememberMe: true,
        fallbackPresetKey: 'sdrf',
      );

      final state = container.read(authProvider);
      expect(success, true);
      expect(state.isAuthenticated, true);
      expect(state.currentUser!.badgeId, 'SDRF-CMD-108');
    });

    test('logout clears user profile and session', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);
      await notifier.quickLogin('citizen');
      expect(container.read(authProvider).isAuthenticated, true);

      await notifier.logout();
      expect(container.read(authProvider).isAuthenticated, false);
      expect(container.read(authProvider).currentUser, null);
    });

    test('setSwitchingProfile toggles mode and clears banner messages', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);
      notifier.setError('Some test error');
      expect(container.read(authProvider).errorMessage, 'Some test error');

      notifier.setSwitchingProfile(true);
      expect(container.read(authProvider).isSwitchingProfile, true);
      expect(container.read(authProvider).errorMessage, null);
    });
  });
}
