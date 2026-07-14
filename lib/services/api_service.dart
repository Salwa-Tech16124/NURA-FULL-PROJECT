import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobile/core/constants/app_config.dart';
import 'package:mobile/services/auth_service.dart';

class ApiService {
  ApiService._internal();
  static final ApiService instance = ApiService._internal();

  Future<Map<String, String>> _headers() async {
    final token = await AuthService.instance.getStoredToken();
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _uri(String path) => Uri.parse('${AppConfig.baseUrl}$path');

  Future<dynamic> get(String path) async {
    final headers = await _headers();
    final resp = await http.get(_uri(path), headers: headers);
    return _processResponse(resp);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final headers = await _headers();
    final resp = await http.post(_uri(path), headers: headers, body: jsonEncode(body));
    return _processResponse(resp);
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final headers = await _headers();
    final resp = await http.put(_uri(path), headers: headers, body: jsonEncode(body));
    return _processResponse(resp);
  }

  Future<void> delete(String path) async {
    final headers = await _headers();
    final resp = await http.delete(_uri(path), headers: headers);
    _processResponse(resp);
  }

  dynamic _processResponse(http.Response resp) {
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      if (resp.body.isEmpty) return null;
      return jsonDecode(resp.body);
    }
    String message = 'Request failed';
    try {
      final body = jsonDecode(resp.body);
      message = body['detail'] ?? body['message'] ?? message;
    } catch (_) {}
    throw Exception(message);
  }

  // High-level endpoints
  Future<Map<String, dynamic>> getDashboard() async => Map<String, dynamic>.from(await get('/dashboard'));

  // Medicines
  Future<Map<String, dynamic>> createMedicine(Map<String, dynamic> payload) async => Map<String, dynamic>.from(await post('/medicines', payload));
  Future<List<dynamic>> listMedicines() async => List<dynamic>.from(await get('/medicines'));
  Future<Map<String, dynamic>> getMedicine(int id) async => Map<String, dynamic>.from(await get('/medicines/$id'));
  Future<Map<String, dynamic>> updateMedicine(int id, Map<String, dynamic> payload) async => Map<String, dynamic>.from(await put('/medicines/$id', payload));
  Future<void> deleteMedicine(int id) async => await delete('/medicines/$id');

  // Appointments
  Future<Map<String, dynamic>> createAppointment(Map<String, dynamic> payload) async => Map<String, dynamic>.from(await post('/appointments', payload));
  Future<List<dynamic>> listAppointments() async => List<dynamic>.from(await get('/appointments'));
  Future<Map<String, dynamic>> getAppointment(int id) async => Map<String, dynamic>.from(await get('/appointments/$id'));
  Future<Map<String, dynamic>> updateAppointment(int id, Map<String, dynamic> payload) async => Map<String, dynamic>.from(await put('/appointments/$id', payload));
  Future<void> deleteAppointment(int id) async => await delete('/appointments/$id');

  // Medical reports
  Future<Map<String, dynamic>> createReport(Map<String, dynamic> payload) async => Map<String, dynamic>.from(await post('/medical-reports', payload));
  Future<List<dynamic>> listReports() async => List<dynamic>.from(await get('/medical-reports'));
  Future<Map<String, dynamic>> getReport(int id) async => Map<String, dynamic>.from(await get('/medical-reports/$id'));
  Future<Map<String, dynamic>> updateReport(int id, Map<String, dynamic> payload) async => Map<String, dynamic>.from(await put('/medical-reports/$id', payload));
  Future<void> deleteReport(int id) async => await delete('/medical-reports/$id');

  // Profile
  Future<Map<String, dynamic>> getProfile() async => Map<String, dynamic>.from(await get('/profile'));
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> payload) async => Map<String, dynamic>.from(await put('/profile', payload));

  // AI Chat
  Future<String> aiChat(String prompt) async {
    final res = await post('/ai/chat', {'prompt': prompt});
    if (res is Map && res.containsKey('reply')) return res['reply'].toString();
    return res.toString();
  }
}
