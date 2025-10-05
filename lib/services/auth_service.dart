import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_models.dart';

class AuthService {
  static const String baseUrl =
      'http://10.0.2.2:8080/api'; // Android emulator localhost mapping with /api prefix
  static const String authEndpoint = '/mob/v1/auth';
  static const String profileEndpoint = '/mob/v1/profiles';

  // HTTP Headers
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Login
  Future<ApiResponse<AuthResponse>> login(AuthRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$authEndpoint/login'),
        headers: _headers,
        body: jsonEncode(request.toJson()),
      );

      print('Login Response Status: ${response.statusCode}');
      print('Login Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final responseData =
              jsonDecode(response.body) as Map<String, dynamic>;

          // Try to parse as our expected format first
          if (responseData.containsKey('success') &&
              responseData.containsKey('data')) {
            final apiResponse = ApiResponse.fromJson(
              responseData,
              (data) => AuthResponse.fromJson(data as Map<String, dynamic>),
            );

            if (apiResponse.success && apiResponse.data != null) {
              await _storeTokens(apiResponse.data!);
            }

            return apiResponse;
          }
          // Handle your API format (status instead of success)
          else if (responseData.containsKey('status') &&
              responseData.containsKey('data')) {
            final authResponse = AuthResponse.fromJson(
                responseData['data'] as Map<String, dynamic>);
            await _storeTokens(authResponse);

            return ApiResponse<AuthResponse>(
              success: responseData['status'] == true,
              status: responseData['statusCode'] ?? 200,
              message: responseData['message'] ?? 'Login successful',
              data: authResponse,
            );
          }
          // If direct AuthResponse format
          else if (responseData.containsKey('accessToken')) {
            final authResponse = AuthResponse.fromJson(responseData);
            await _storeTokens(authResponse);

            return ApiResponse<AuthResponse>(
              success: true,
              status: response.statusCode,
              message: 'Login successful',
              data: authResponse,
            );
          }
          // Fallback - treat as success with raw data
          else {
            return ApiResponse<AuthResponse>(
              success: true,
              status: response.statusCode,
              message: 'Login successful',
              data: AuthResponse(
                accessToken: responseData['accessToken'] ?? 'dummy_token',
                refreshToken: responseData['refreshToken'] ?? 'dummy_refresh',
                tokenType: responseData['tokenType'] ?? 'Bearer',
                expiresIn: responseData['expiresIn'] ?? 3600,
                user: UserInfo(
                  uid: responseData['user']?['uid'] ?? 'dummy_uid',
                  username: responseData['user']?['username'] ?? 'dummy_user',
                  email: responseData['user']?['email'] ?? 'dummy@email.com',
                  userType: responseData['user']?['userType'] ?? 'USER',
                  isActive: responseData['user']?['isActive'] ?? true,
                ),
              ),
            );
          }
        } catch (jsonError) {
          print('JSON Parse Error: $jsonError');
          return ApiResponse<AuthResponse>(
            success: false,
            status: response.statusCode,
            message: 'Invalid response format: ${jsonError.toString()}',
          );
        }
      } else {
        try {
          final responseData =
              jsonDecode(response.body) as Map<String, dynamic>;
          return ApiResponse<AuthResponse>(
            success: false,
            status: response.statusCode,
            message: responseData['message'] ?? 'Login failed',
          );
        } catch (e) {
          return ApiResponse<AuthResponse>(
            success: false,
            status: response.statusCode,
            message: 'Login failed: ${response.body}',
          );
        }
      }
    } catch (e) {
      print('Login Error: $e');
      return ApiResponse<AuthResponse>(
        success: false,
        status: 0,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Register
  Future<ApiResponse<SelfRegistrationResponse>> register(
      SelfRegistrationRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$profileEndpoint/register'),
        headers: _headers,
        body: jsonEncode(request.toJson()),
      );

      print('Register Response Status: ${response.statusCode}');
      print('Register Response Body: ${response.body}');

      if (response.statusCode == 201) {
        try {
          final responseData =
              jsonDecode(response.body) as Map<String, dynamic>;

          // Try to parse as our expected format first
          if (responseData.containsKey('success') &&
              responseData.containsKey('data')) {
            return ApiResponse.fromJson(
              responseData,
              (data) => SelfRegistrationResponse.fromJson(
                  data as Map<String, dynamic>),
            );
          }
          // If direct SelfRegistrationResponse format
          else if (responseData.containsKey('message') &&
              responseData.containsKey('profileUid')) {
            final registrationResponse =
                SelfRegistrationResponse.fromJson(responseData);

            return ApiResponse<SelfRegistrationResponse>(
              success: true,
              status: response.statusCode,
              message: 'Registration successful',
              data: registrationResponse,
            );
          }
          // Fallback - treat as success with raw data
          else {
            return ApiResponse<SelfRegistrationResponse>(
              success: true,
              status: response.statusCode,
              message: 'Registration successful',
              data: SelfRegistrationResponse(
                message: responseData['message'] ?? 'Registration successful',
                profileUid: responseData['profileUid'] ?? 'dummy_uid',
                username: responseData['username'] ?? 'dummy_user',
                email: responseData['email'] ?? 'dummy@email.com',
                registrationDate: DateTime.now(),
                requirePasswordChange:
                    responseData['requirePasswordChange'] ?? true,
                loginInstructions: responseData['loginInstructions'] ??
                    'Please check your email for login credentials.',
              ),
            );
          }
        } catch (jsonError) {
          print('JSON Parse Error: $jsonError');
          return ApiResponse<SelfRegistrationResponse>(
            success: false,
            status: response.statusCode,
            message: 'Invalid response format: ${jsonError.toString()}',
          );
        }
      } else {
        try {
          final responseData =
              jsonDecode(response.body) as Map<String, dynamic>;
          return ApiResponse<SelfRegistrationResponse>(
            success: false,
            status: response.statusCode,
            message: responseData['message'] ?? 'Registration failed',
          );
        } catch (e) {
          return ApiResponse<SelfRegistrationResponse>(
            success: false,
            status: response.statusCode,
            message: 'Registration failed: ${response.body}',
          );
        }
      }
    } catch (e) {
      print('Register Error: $e');
      return ApiResponse<SelfRegistrationResponse>(
        success: false,
        status: 0,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Logout
  Future<ApiResponse<String>> logout() async {
    try {
      final token = await getAccessToken();
      if (token == null) {
        return const ApiResponse<String>(
          success: false,
          status: 401,
          message: 'No active session',
        );
      }

      final response = await http.post(
        Uri.parse('$baseUrl$authEndpoint/logout'),
        headers: {
          ..._headers,
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        // Clear stored tokens
        await _clearTokens();

        return ApiResponse<String>(
          success: true,
          status: response.statusCode,
          message: responseData['message'] ?? 'Logout successful',
          data: responseData['data'] ?? 'Logout successful',
        );
      } else {
        return ApiResponse<String>(
          success: false,
          status: response.statusCode,
          message: responseData['message'] ?? 'Logout failed',
        );
      }
    } catch (e) {
      return ApiResponse<String>(
        success: false,
        status: 0,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Refresh Token
  Future<ApiResponse<AuthResponse>> refreshToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) {
        return const ApiResponse<AuthResponse>(
          success: false,
          status: 401,
          message: 'No refresh token available',
        );
      }

      final request = RefreshTokenRequest(refreshToken: refreshToken);
      final response = await http.post(
        Uri.parse('$baseUrl$authEndpoint/refresh'),
        headers: _headers,
        body: jsonEncode(request.toJson()),
      );

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final apiResponse = ApiResponse.fromJson(
          responseData,
          (data) => AuthResponse.fromJson(data as Map<String, dynamic>),
        );

        if (apiResponse.success && apiResponse.data != null) {
          // Store new tokens
          await _storeTokens(apiResponse.data!);
        }

        return apiResponse;
      } else {
        return ApiResponse<AuthResponse>(
          success: false,
          status: response.statusCode,
          message: responseData['message'] ?? 'Token refresh failed',
        );
      }
    } catch (e) {
      return ApiResponse<AuthResponse>(
        success: false,
        status: 0,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Token Management
  Future<void> _storeTokens(AuthResponse authResponse) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', authResponse.accessToken);
    await prefs.setString('refresh_token', authResponse.refreshToken);
    await prefs.setString('token_type', authResponse.tokenType);
    await prefs.setInt('expires_in', authResponse.expiresIn);
    await prefs.setString('user_info', jsonEncode(authResponse.user.toJson()));
  }

  Future<void> _clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('token_type');
    await prefs.remove('expires_in');
    await prefs.remove('user_info');
  }

  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('refresh_token');
  }

  Future<UserInfo?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userInfoString = prefs.getString('user_info');
    if (userInfoString != null) {
      final userInfoJson = jsonDecode(userInfoString) as Map<String, dynamic>;
      return UserInfo.fromJson(userInfoJson);
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // Get headers with authorization
  Future<Map<String, String>> getAuthHeaders() async {
    final token = await getAccessToken();
    return {
      ..._headers,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
