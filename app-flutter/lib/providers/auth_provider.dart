import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/services.dart';

/// State representation for user authentication and active terminal session.
class AuthState {
  final UserProfile? currentUser;
  final bool isAuthenticated;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final bool isSwitchingProfile;

  const AuthState({
    this.currentUser,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.isSwitchingProfile = false,
  });

  AuthState copyWith({
    UserProfile? currentUser,
    bool? isAuthenticated,
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    bool? isSwitchingProfile,
    bool clearUser = false,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return AuthState(
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
      isSwitchingProfile: isSwitchingProfile ?? this.isSwitchingProfile,
    );
  }
}

/// Riverpod Notifier for authentication
class AuthNotifier extends Notifier<AuthState> {
  static const String _storageKey = 'bharat-lens-storage';
  static const String _userSubKey = 'currentUser';
  static const String _authSubKey = 'isAuthenticated';

  @override
  AuthState build() {
    _loadPersistedSession();
    return const AuthState();
  }

  Future<void> _loadPersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final stateMap = decoded['state'] as Map<String, dynamic>? ?? decoded;
        final isAuth = stateMap[_authSubKey] as bool? ?? false;
        final userRaw = stateMap[_userSubKey] as Map<String, dynamic>?;

        if (isAuth && userRaw != null) {
          final user = UserProfile.fromJson(userRaw);
          state = state.copyWith(
            currentUser: user,
            isAuthenticated: true,
          );
        }
      }
    } catch (_) {
      // Graceful fallback to unauthenticated
    }
  }

  Future<void> _persistSession(UserProfile? user, bool isAuth) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!isAuth || user == null) {
        await prefs.remove(_storageKey);
      } else {
        final payload = {
          'state': {
            _userSubKey: user.toJson(),
            _authSubKey: true,
          }
        };
        await prefs.setString(_storageKey, jsonEncode(payload));
      }
    } catch (_) {
      // Storage failure non-fatal
    }
  }

  void setSwitchingProfile(bool switching) {
    state = state.copyWith(
      isSwitchingProfile: switching,
      clearError: true,
      clearSuccess: true,
    );
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }

  void setError(String error) {
    state = state.copyWith(errorMessage: error, clearSuccess: true, isLoading: false);
  }

  /// Submit manual form credentials
  Future<bool> loginWithCredentials({
    required String emailOrBadge,
    required String password,
    required bool enable2FA,
    required String otpCode,
    required bool rememberMe,
    required String fallbackPresetKey,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);

    if (emailOrBadge.trim().isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Please enter your Official Email or Officer Badge ID.',
      );
      return false;
    }

    if (password.trim().isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Please enter your Security Passcode.',
      );
      return false;
    }

    if (enable2FA && otpCode.trim().length < 6) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Please enter the 6-digit 2FA Security Token.',
      );
      return false;
    }

    // Realistic auth delay
    await Future.delayed(const Duration(milliseconds: 600));

    // Match existing preset user or construct dynamic profile
    UserProfile? matchedUser;
    for (final preset in MockData.presetUsers.values) {
      if (preset.email.toLowerCase() == emailOrBadge.trim().toLowerCase() ||
          preset.badgeId.toLowerCase() == emailOrBadge.trim().toLowerCase()) {
        matchedUser = preset;
        break;
      }
    }

    if (matchedUser == null) {
      final basePreset = MockData.presetUsers[fallbackPresetKey] ?? MockData.presetUsers['gsi']!;
      final isEmail = emailOrBadge.contains('@');
      matchedUser = basePreset.copyWith(
        email: isEmail ? emailOrBadge.trim() : '${emailOrBadge.trim().toLowerCase()}@disaster-ops.gov.in',
        badgeId: isEmail ? 'GOI-DIS-991' : emailOrBadge.trim().toUpperCase(),
      );
    }

    if (rememberMe) {
      await _persistSession(matchedUser, true);
    }

    state = state.copyWith(
      currentUser: matchedUser,
      isAuthenticated: true,
      isLoading: false,
      isSwitchingProfile: false,
      successMessage: 'Authentication Successful! Welcome, ${matchedUser.name}.',
    );
    return true;
  }

  /// Direct authentication (matching React useStore.login)
  void login(UserProfile user) {
    _persistSession(user, true);
    state = state.copyWith(
      currentUser: user,
      isAuthenticated: true,
      isLoading: false,
      isSwitchingProfile: false,
      successMessage: 'Authenticated as ${user.name} (${user.role}). Entering Command Center...',
    );
  }

  /// Instant 1-click login using a preset
  Future<bool> quickLogin(String presetKey) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    await Future.delayed(const Duration(milliseconds: 400));

    final user = MockData.presetUsers[presetKey] ?? MockData.presetUsers['gsi']!;
    await _persistSession(user, true);

    state = state.copyWith(
      currentUser: user,
      isAuthenticated: true,
      isLoading: false,
      isSwitchingProfile: false,
      successMessage: 'Authenticated as ${user.name} (${user.role}). Entering Command Center...',
    );
    return true;
  }

  /// MeriPehchaan (National SSO Jan Parichay) verification
  Future<bool> ssoLogin([String presetKey = 'ndma']) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    await Future.delayed(const Duration(milliseconds: 650));

    final ssoUser = MockData.presetUsers[presetKey] ?? MockData.presetUsers['ndma']!;
    await _persistSession(ssoUser, true);

    state = state.copyWith(
      currentUser: ssoUser,
      isAuthenticated: true,
      isLoading: false,
      isSwitchingProfile: false,
      successMessage: 'MeriPehchaan Jan Parichay SSO Verified. Logged in as ${ssoUser.name}.',
    );
    return true;
  }

  /// Log out from active terminal
  Future<void> logout() async {
    await _persistSession(null, false);
    state = state.copyWith(
      clearUser: true,
      isAuthenticated: false,
      isLoading: false,
      isSwitchingProfile: false,
      clearError: true,
      clearSuccess: true,
    );
  }
}

/// Provider for AuthNotifier
final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
