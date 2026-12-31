import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;

class StravaAuthService {
  static final StravaAuthService instance = StravaAuthService._init();
  
  // IMPORTANT: Set your Strava API credentials before building.
  // Register your app at https://www.strava.com/settings/api
  // For production, consider loading these from a secure config or env vars.
  static const String _clientId = 'YOUR_STRAVA_CLIENT_ID';
  static const String _clientSecret = 'YOUR_STRAVA_CLIENT_SECRET';
  
  // The redirect URI scheme must match your AndroidManifest and Info.plist
  static const String _redirectUriScheme = 'habitkit';
  static const String _redirectUri = '$_redirectUriScheme://strava-auth';

  final _storage = const FlutterSecureStorage();
  
  static const String _keyAccessToken = 'strava_access_token';
  static const String _keyRefreshToken = 'strava_refresh_token';
  static const String _keyExpiresAt = 'strava_expires_at';

  StravaAuthService._init();

  /// Initiates the OAuth flow using the device's secure browser.
  Future<bool> authenticate() async {
    try {
      final url = Uri.https('www.strava.com', '/oauth/mobile/authorize', {
        'client_id': _clientId,
        'redirect_uri': _redirectUri,
        'response_type': 'code',
        'approval_prompt': 'auto',
        'scope': 'activity:read_all',
      });

      // Opens the browser and waits for the redirect
      final result = await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: _redirectUriScheme,
      );

      final code = Uri.parse(result).queryParameters['code'];
      
      if (code != null) {
        return await _exchangeCodeForToken(code);
      }
      return false;
    } catch (e) {
      debugPrint('Strava Auth Error: $e');
      return false;
    }
  }

  /// Exchanges the authorization code for an access and refresh token.
  Future<bool> _exchangeCodeForToken(String code) async {
    try {
      final response = await http.post(
        Uri.parse('https://www.strava.com/oauth/token'),
        body: {
          'client_id': _clientId,
          'client_secret': _clientSecret,
          'code': code,
          'grant_type': 'authorization_code',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _saveTokens(
          data['access_token'],
          data['refresh_token'],
          data['expires_at'],
        );
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Token Exchange Error: $e');
      return false;
    }
  }

  /// Refreshes the access token if it has expired.
  Future<String?> getValidAccessToken() async {
    final accessToken = await _storage.read(key: _keyAccessToken);
    final expiresAtStr = await _storage.read(key: _keyExpiresAt);
    final refreshToken = await _storage.read(key: _keyRefreshToken);

    if (accessToken == null || expiresAtStr == null || refreshToken == null) {
      return null;
    }

    final expiresAt = int.tryParse(expiresAtStr) ?? 0;
    final now = (DateTime.now().millisecondsSinceEpoch / 1000).round();

    // Add a 5 minute buffer to expiry
    if (now >= (expiresAt - 300)) {
      final success = await _refreshAccessToken(refreshToken);
      if (success) {
        return await _storage.read(key: _keyAccessToken);
      } else {
        return null;
      }
    }

    return accessToken;
  }

  Future<bool> _refreshAccessToken(String refreshToken) async {
    try {
      final response = await http.post(
        Uri.parse('https://www.strava.com/oauth/token'),
        body: {
          'client_id': _clientId,
          'client_secret': _clientSecret,
          'refresh_token': refreshToken,
          'grant_type': 'refresh_token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _saveTokens(
          data['access_token'],
          data['refresh_token'],
          data['expires_at'],
        );
        return true;
      }
      
      // If refresh fails permanently, log out the user
      await disconnect();
      return false;
    } catch (e) {
      debugPrint('Token Refresh Error: $e');
      return false;
    }
  }

  Future<void> _saveTokens(String accessToken, String refreshToken, int expiresAt) async {
    await _storage.write(key: _keyAccessToken, value: accessToken);
    await _storage.write(key: _keyRefreshToken, value: refreshToken);
    await _storage.write(key: _keyExpiresAt, value: expiresAt.toString());
  }

  /// Checks if the user is currently connected to Strava.
  Future<bool> isConnected() async {
    final token = await _storage.read(key: _keyRefreshToken);
    return token != null;
  }

  /// Removes all stored Strava credentials.
  Future<void> disconnect() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyExpiresAt);
  }
}
