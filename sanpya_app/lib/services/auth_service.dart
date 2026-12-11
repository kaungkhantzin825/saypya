import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  String? _token;
  bool _isLoading = true;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null && _currentUser != null;

  /// Turns any thrown object into something worth putting on screen.
  /// A transport failure (no status code) gets the localised network message
  /// rather than a raw Dart exception string.
  String _readableError(Object error) {
    if (error is ApiException) {
      return error.isTransportFailure ? tr('connection_error') : error.message;
    }
    return error.toString().replaceAll('Exception: ', '');
  }

  // Initialize service, check for saved auth
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(AppConstants.tokenKey);
      final userJsonString = prefs.getString(AppConstants.userKey);

      if (_token != null && userJsonString != null) {
        final Map<String, dynamic> userMap = json.decode(userJsonString);
        _currentUser = User.fromJson(userMap);
        // Set token in ApiService
        ApiService().setToken(_token);
      }
    } catch (e) {
      debugPrint('Auth initialization failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login method
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService().post('/login', {
        'email': email,
        'password': password,
      });

      if (response['success'] == true) {
        _token = response['token'] as String;
        final userMap = response['user'] as Map<String, dynamic>;
        _currentUser = User.fromJson(userMap);

        // Save to Shared Preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, _token!);
        await prefs.setString(AppConstants.userKey, json.encode(userMap));

        // Inject token into API client
        ApiService().setToken(_token);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Whether the academy currently accepts self-service signups.
  ///
  /// Mirrors the web's admin-controlled `registration_enabled` setting, so the
  /// app does not offer a Sign Up form the server will reject. Fails open: if
  /// the check cannot run, showing the form is friendlier than blocking signup.
  Future<bool> registrationEnabled() async {
    try {
      final response = await ApiService().get('/app-config');
      return response?['config']?['registration_enabled'] != false;
    } catch (_) {
      return true;
    }
  }

  /// Step 1 of signup: validate the details and ask the server to email a
  /// 6-digit code. **No account exists yet** — see [verifyRegistration].
  ///
  /// This matches the web flow, where `RegisteredUserController::store` parks
  /// the payload and emails a verification link instead of creating the user.
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
    String? country,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService().post('/register', {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'phone': phone,
        'country': country,
      });

      return {
        'success': response['success'] == true,
        'message': response['message'] ?? '',
        'email': response['email'] ?? email,
      };
    } catch (e) {
      return {'success': false, 'message': _readableError(e)};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Step 2 of signup: exchange the emailed code for a real account.
  ///
  /// On success the server creates the user as `active` (email proven, no admin
  /// approval) and returns a Sanctum token, so the student lands signed in —
  /// the same end state the web reaches when the link is clicked.
  Future<Map<String, dynamic>> verifyRegistration({
    required String email,
    required String code,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService().post('/register/verify', {
        'email': email,
        'code': code,
      });

      final token = response['token'] as String?;
      final userMap = response['user'] as Map<String, dynamic>?;

      if (token != null && userMap != null) {
        _token = token;
        _currentUser = User.fromJson(userMap);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, token);
        await prefs.setString(AppConstants.userKey, json.encode(userMap));

        ApiService().setToken(token);
      }

      return {
        'success': true,
        'message': response['message'] ?? '',
        'signed_in': isAuthenticated,
      };
    } catch (e) {
      return {'success': false, 'message': _readableError(e)};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Asks the server to email a fresh code for a still-pending registration.
  Future<Map<String, dynamic>> resendRegistrationCode(String email) async {
    try {
      final response = await ApiService().post('/register/resend', {
        'email': email,
      });
      return {
        'success': response['success'] == true,
        'message': response['message'] ?? '',
      };
    } catch (e) {
      return {'success': false, 'message': _readableError(e)};
    }
  }

  // Logout method
  Future<void> logout() async {
    try {
      // call server logout (don't let errors block local clean up)
      await ApiService().post('/logout', {});
    } catch (e) {
      debugPrint('Server-side logout failed, proceeding with local logout: $e');
    }

    _currentUser = null;
    _token = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);

    ApiService().setToken(null);
    notifyListeners();
  }

  // Local updates to the user profile (e.g. after profile edit)
  Future<void> updateCurrentUser(User user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userKey, json.encode(user.toJson()));
    notifyListeners();
  }
}
