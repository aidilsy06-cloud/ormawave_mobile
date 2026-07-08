import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class ApiClient {
  final http.Client _client = http.Client();

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyToken);
    
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    log('GET Request: $url');
    try {
      final headers = await _getHeaders();
      final response = await _client.get(url, headers: headers);
      return _processResponse(response);
    } on SocketException {
      throw 'Tidak ada koneksi internet. Silakan periksa jaringan Anda.';
    } catch (e) {
      log('GET Error: $e');
      rethrow;
    }
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    log('POST Request: $url, Body: $body');
    try {
      final headers = await _getHeaders();
      final response = await _client.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );
      return _processResponse(response);
    } on SocketException {
      throw 'Tidak ada koneksi internet. Silakan periksa jaringan Anda.';
    } catch (e) {
      log('POST Error: $e');
      rethrow;
    }
  }

  Future<dynamic> delete(String endpoint) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    log('DELETE Request: $url');
    try {
      final headers = await _getHeaders();
      final response = await _client.delete(url, headers: headers);
      return _processResponse(response);
    } on SocketException {
      throw 'Tidak ada koneksi internet. Silakan periksa jaringan Anda.';
    } catch (e) {
      log('DELETE Error: $e');
      rethrow;
    }
  }

  // Multi-part post for image uploads (e.g., event poster)
  Future<dynamic> postMultipart(
    String endpoint, 
    Map<String, String> fields, 
    {String? imagePath, String imageKey = 'image'}
  ) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    log('POST Multipart Request: $url, Fields: $fields');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.keyToken);

      final request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      });

      request.fields.addAll(fields);

      if (imagePath != null && imagePath.isNotEmpty) {
        final imageFile = File(imagePath);
        if (await imageFile.exists()) {
          request.files.add(
            await http.MultipartFile.fromPath(imageKey, imagePath),
          );
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _processResponse(response);
    } on SocketException {
      throw 'Tidak ada koneksi internet. Silakan periksa jaringan Anda.';
    } catch (e) {
      log('Multipart Error: $e');
      rethrow;
    }
  }

  dynamic _processResponse(http.Response response) {
    log('Response Code: ${response.statusCode}');
    log('Response Body: ${response.body}');
    
    final int statusCode = response.statusCode;
    dynamic responseBody;
    try {
      responseBody = jsonDecode(response.body);
    } catch (_) {
      responseBody = response.body;
    }

    if (statusCode >= 200 && statusCode < 300) {
      return responseBody;
    } else {
      // Laravel standard validation or error responses
      String errorMessage = 'Terjadi kesalahan sistem';
      if (responseBody is Map) {
        if (responseBody.containsKey('message')) {
          errorMessage = responseBody['message'];
        } else if (responseBody.containsKey('error')) {
          errorMessage = responseBody['error'];
        } else if (responseBody.containsKey('errors')) {
          // Validation errors
          final errors = responseBody['errors'];
          if (errors is Map && errors.isNotEmpty) {
            errorMessage = errors.values.first.toString();
            // clean formatting
            errorMessage = errorMessage.replaceAll('[', '').replaceAll(']', '');
          }
        }
      }
      throw errorMessage;
    }
  }
}
