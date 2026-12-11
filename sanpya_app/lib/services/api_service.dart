import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../core/constants.dart';

/// Raised for any non-2xx API response, and for transport failures.
///
/// [message] is the server's own `message` field whenever there is one, so the
/// UI can display it as-is. A null [statusCode] means the request never got a
/// response at all (no connectivity, DNS failure, timeout).
///
/// Previously every failure was re-wrapped in the transport catch block, so a
/// validation error surfaced to the user as
/// `"Failed to perform POST request: Exception: That code is not correct."`
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  bool get isTransportFailure => statusCode == null;

  @override
  String toString() => message;
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  /// Decodes the body and either returns it or throws an [ApiException]
  /// carrying the server's message.
  dynamic _handleResponse(http.Response response) {
    dynamic body;
    try {
      body = json.decode(response.body);
    } catch (_) {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = (body is Map && body['message'] is String)
        ? body['message'] as String
        : 'Something went wrong (status ${response.statusCode}).';

    throw ApiException(message, statusCode: response.statusCode);
  }

  String _transportMessage(Object error) {
    if (error is SocketException) {
      return 'Could not reach the server. Please check your connection and try again.';
    }
    if (error is HttpException) {
      return 'The server closed the connection. Please try again.';
    }
    return 'Network error: $error';
  }

  // GET
  Future<dynamic> get(String endpoint) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await http.get(uri, headers: _getHeaders());
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(_transportMessage(e));
    }
  }

  // POST
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await http.post(
        uri,
        headers: _getHeaders(),
        body: json.encode(body),
      );
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(_transportMessage(e));
    }
  }

  // Multipart POST (for profile update with avatar)
  Future<dynamic> multipart(
    String endpoint, {
    Map<String, String>? fields,
    File? avatarFile,
  }) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final request = http.MultipartRequest('POST', uri);

      // Note: no explicit Content-Type — http sets it with the multipart boundary.
      if (_token != null) {
        request.headers['Authorization'] = 'Bearer $_token';
      }
      request.headers['Accept'] = 'application/json';

      if (fields != null) {
        request.fields.addAll(fields);
      }

      if (avatarFile != null) {
        final stream = http.ByteStream(avatarFile.openRead());
        final length = await avatarFile.length();
        final multipartFile = http.MultipartFile(
          'avatar',
          stream,
          length,
          filename: avatarFile.path.split(RegExp(r'[/\\]')).last,
          contentType: MediaType('image', 'jpeg'),
        );
        request.files.add(multipartFile);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(_transportMessage(e));
    }
  }
}
