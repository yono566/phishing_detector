import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://192.168.1.8:8000";

  /// Sends a URL to the backend for phishing analysis.
  static Future<Map<String, dynamic>> detectUrl(String urlToCheck) async {
    // PERBAIKAN: Tambahkan /api/
    final uri = Uri.parse('$baseUrl/api/detect'); 
    
    try {
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'url': urlToCheck}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        final errorMsg = _parseError(response.body);
        throw Exception(errorMsg);
      }
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
  }

  /// Retrieves the scans history log from the backend.
  static Future<List<dynamic>> fetchHistory() async {
    // PERBAIKAN: Tambahkan /api/
    final uri = Uri.parse('$baseUrl/api/history'); 
    
    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        throw Exception('Server mengembalikan status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal mengambil riwayat: $e');
    }
  }

  static String _parseError(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map && decoded.containsKey('detail')) {
        return decoded['detail'].toString();
      }
    } catch (_) {}
    return 'Terjadi kesalahan pada server.';
  }
}