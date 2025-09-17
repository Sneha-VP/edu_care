import 'dart:io';
import 'package:dio/dio.dart';
import 'constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio;

  ApiService._internal(this._dio);

  static final ApiService instance = ApiService._internal(
    Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    ),
  );

  Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConstants.tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConstants.tokenKey);
  }

  Options _authOptions(String? token) {
    return Options(
      headers: token != null ? {'Authorization': 'Bearer $token'} : {},
    );
  }

  Future<Response> post(String path,
      {FormData? form,
      Map<String, dynamic>? data,
      bool requiresAuth = false}) async {
    final token = requiresAuth ? await getToken() : null;
    return await _dio.post(path,
        data: form ?? data, options: _authOptions(token));
  }

  Future<Response> get(String path, {bool requiresAuth = false}) async {
    final token = requiresAuth ? await getToken() : null;
    return await _dio.get(path, options: _authOptions(token));
  }
}
