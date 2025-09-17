import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/api_service.dart';

class AuthController with ChangeNotifier {
  bool loading = false;
  String? token;

  Future<bool> login({
    required String countryCode,
    required String phone,
  }) async {
    try {
      loading = true;
      notifyListeners();

      final form = FormData.fromMap({
        'country_code': countryCode,
        'phone': phone,
      });

      final resp = await ApiService.instance.post('otp_verified', form: form);

      print("🔹 Login API status: ${resp.statusCode}");
      print("🔹 Login API response: ${resp.data}");

      if (resp.statusCode == 200 || resp.statusCode == 201 || resp.statusCode == 202) {
        final data = resp.data;

        // ✅ Access token is inside "token" object
        final access = data['token'] != null ? data['token']['access'] : null;

        if (access != null) {
          token = access.toString();
          await ApiService.instance.setToken(token!);

          loading = false;
          notifyListeners();
          return true;
        }
      }

      loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      loading = false;
      notifyListeners();
      print("❌ Login error: $e");
      return false;
    }
  }
}
