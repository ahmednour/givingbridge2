import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../core/constants/api_constants.dart';
import '../core/config/env_config.dart';
import '../services/api_service.dart';
import '../services/csrf_service.dart';

/// Base repository class with common functionality
abstract class BaseRepository {
  String get baseUrl => EnvConfig.apiBaseUrl;

  Future<Map<String, String>> _getHeaders({bool includeAuth = false}) async {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };

    if (includeAuth) {
      String? token = await ApiService.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      // Add CSRF token for authenticated requests
      try {
        final csrfToken = await CsrfService.getToken();
        if (csrfToken != null) {
          headers['X-CSRF-Token'] = csrfToken;
        }
      } catch (e) {
        print('⚠️ Warning: Could not get CSRF token: $e');
        // Continue without CSRF token - server will reject if required
      }
    }

    return headers;
  }

  Future<http.Response> get(String endpoint, {bool includeAuth = false}) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl$endpoint'),
          headers: await _getHeaders(includeAuth: includeAuth),
        )
        .timeout(APIConstants.receiveTimeout);
    return response;
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> body,
      {bool includeAuth = false}) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$endpoint'),
          headers: await _getHeaders(includeAuth: includeAuth),
          body: jsonEncode(body),
        )
        .timeout(APIConstants.sendTimeout);
    return response;
  }

  Future<http.Response> postMultipart(
    String endpoint,
    Map<String, String> fields, {
    Map<String, String>? files,
    bool includeAuth = false,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    // Add headers
    if (includeAuth) {
      String? token = await ApiService.getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Add CSRF token for authenticated requests
      try {
        final csrfToken = await CsrfService.getToken();
        if (csrfToken != null) {
          request.headers['X-CSRF-Token'] = csrfToken;
        }
      } catch (e) {
        print('⚠️ Warning: Could not get CSRF token: $e');
        // Continue without CSRF token - server will reject if required
      }
    }

    // Add fields
    request.fields.addAll(fields);

    // Add files with explicit MIME type (web-compatible)
    if (files != null) {
      for (var entry in files.entries) {
        // Use XFile and fromBytes for web compatibility
        final xFile = XFile(entry.value);
        final bytes = await xFile.readAsBytes();

        // Get filename from XFile (preserves extension) or extract from path
        String filename = xFile.name;
        if (filename.isEmpty || !filename.contains('.')) {
          // Fallback: extract from path
          filename = entry.value.split('/').last.split('\\').last;
        }

        // Ensure filename has extension, use MIME type to determine
        if (!filename.contains('.')) {
          final mimeType = lookupMimeType(entry.value) ??
              xFile.mimeType ??
              'application/octet-stream';
          final extension = _getExtensionFromMimeType(mimeType);
          filename = '$filename$extension';
        }

        // Get MIME type from filename or XFile
        final mimeType =
            lookupMimeType(filename) ?? xFile.mimeType ?? 'image/jpeg';

        final file = http.MultipartFile.fromBytes(
          entry.key,
          bytes,
          filename: filename,
          contentType: MediaType.parse(mimeType),
        );
        request.files.add(file);
      }
    }

    final streamedResponse =
        await request.send().timeout(APIConstants.sendTimeout);
    return await http.Response.fromStream(streamedResponse);
  }

  /// Helper method to get file extension from MIME type
  String _getExtensionFromMimeType(String mimeType) {
    switch (mimeType) {
      case 'image/jpeg':
      case 'image/jpg':
        return '.jpg';
      case 'image/png':
        return '.png';
      case 'image/gif':
        return '.gif';
      case 'image/webp':
        return '.webp';
      default:
        return '.jpg'; // Default to jpg for images
    }
  }

  /// Post multipart request with XFile objects (web-compatible)
  Future<http.Response> postMultipartWithXFiles(
    String endpoint,
    Map<String, String> fields, {
    Map<String, XFile>? xFiles,
    bool includeAuth = false,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    // Add headers
    if (includeAuth) {
      String? token = await ApiService.getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Add CSRF token for authenticated requests
      try {
        final csrfToken = await CsrfService.getToken();
        if (csrfToken != null) {
          request.headers['X-CSRF-Token'] = csrfToken;
        }
      } catch (e) {
        print('⚠️ Warning: Could not get CSRF token: $e');
        // Continue without CSRF token - server will reject if required
      }
    }

    // Add fields
    request.fields.addAll(fields);

    // Add files with explicit MIME type (web-compatible using XFile)
    if (xFiles != null) {
      for (var entry in xFiles.entries) {
        final xFile = entry.value;
        final mimeType =
            lookupMimeType(xFile.name) ?? 'application/octet-stream';
        final bytes = await xFile.readAsBytes();
        final file = http.MultipartFile.fromBytes(
          entry.key,
          bytes,
          filename: xFile.name,
          contentType: MediaType.parse(mimeType),
        );
        request.files.add(file);
      }
    }

    final streamedResponse =
        await request.send().timeout(APIConstants.sendTimeout);
    return await http.Response.fromStream(streamedResponse);
  }

  Future<http.Response> put(String endpoint, Map<String, dynamic> body,
      {bool includeAuth = false}) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl$endpoint'),
          headers: await _getHeaders(includeAuth: includeAuth),
          body: jsonEncode(body),
        )
        .timeout(APIConstants.sendTimeout);
    return response;
  }

  Future<http.Response> putMultipart(
    String endpoint,
    Map<String, String> fields, {
    Map<String, String>? files,
    bool includeAuth = false,
  }) async {
    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('$baseUrl$endpoint'),
    );

    // Add headers
    if (includeAuth) {
      String? token = await ApiService.getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Add CSRF token for authenticated requests
      try {
        final csrfToken = await CsrfService.getToken();
        if (csrfToken != null) {
          request.headers['X-CSRF-Token'] = csrfToken;
        }
      } catch (e) {
        print('⚠️ Warning: Could not get CSRF token: $e');
        // Continue without CSRF token - server will reject if required
      }
    }

    // Add fields
    request.fields.addAll(fields);

    // Add files with explicit MIME type (web-compatible)
    if (files != null) {
      for (var entry in files.entries) {
        // Use XFile and fromBytes for web compatibility
        final xFile = XFile(entry.value);
        final bytes = await xFile.readAsBytes();

        // Get filename from XFile (preserves extension) or extract from path
        String filename = xFile.name;
        if (filename.isEmpty || !filename.contains('.')) {
          // Fallback: extract from path
          filename = entry.value.split('/').last.split('\\').last;
        }

        // Ensure filename has extension, use MIME type to determine
        if (!filename.contains('.')) {
          final mimeType = lookupMimeType(entry.value) ??
              xFile.mimeType ??
              'application/octet-stream';
          final extension = _getExtensionFromMimeType(mimeType);
          filename = '$filename$extension';
        }

        // Get MIME type from filename or XFile
        final mimeType =
            lookupMimeType(filename) ?? xFile.mimeType ?? 'image/jpeg';

        final file = http.MultipartFile.fromBytes(
          entry.key,
          bytes,
          filename: filename,
          contentType: MediaType.parse(mimeType),
        );
        request.files.add(file);
      }
    }

    final streamedResponse =
        await request.send().timeout(APIConstants.sendTimeout);
    return await http.Response.fromStream(streamedResponse);
  }

  /// Put multipart request with XFile objects (web-compatible)
  Future<http.Response> putMultipartWithXFiles(
    String endpoint,
    Map<String, String> fields, {
    Map<String, XFile>? xFiles,
    bool includeAuth = false,
  }) async {
    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('$baseUrl$endpoint'),
    );

    // Add headers
    if (includeAuth) {
      String? token = await ApiService.getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Add CSRF token for authenticated requests
      try {
        final csrfToken = await CsrfService.getToken();
        if (csrfToken != null) {
          request.headers['X-CSRF-Token'] = csrfToken;
        }
      } catch (e) {
        print('⚠️ Warning: Could not get CSRF token: $e');
        // Continue without CSRF token - server will reject if required
      }
    }

    // Add fields
    request.fields.addAll(fields);

    // Add files with explicit MIME type (web-compatible using XFile)
    if (xFiles != null) {
      for (var entry in xFiles.entries) {
        final xFile = entry.value;
        final mimeType =
            lookupMimeType(xFile.name) ?? 'application/octet-stream';
        final bytes = await xFile.readAsBytes();
        final file = http.MultipartFile.fromBytes(
          entry.key,
          bytes,
          filename: xFile.name,
          contentType: MediaType.parse(mimeType),
        );
        request.files.add(file);
      }
    }

    final streamedResponse =
        await request.send().timeout(APIConstants.sendTimeout);
    return await http.Response.fromStream(streamedResponse);
  }

  Future<http.Response> delete(String endpoint,
      {bool includeAuth = false}) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl$endpoint'),
          headers: await _getHeaders(includeAuth: includeAuth),
        )
        .timeout(APIConstants.receiveTimeout);
    return response;
  }

  ApiResponse<T> handleResponse<T>(
      http.Response response, T Function(Map<String, dynamic>) fromJson) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body);
      return ApiResponse.success(fromJson(data));
    } else {
      final error = jsonDecode(response.body);
      return ApiResponse.error(error['message'] ?? 'Request failed');
    }
  }

  ApiResponse<List<T>> handleListResponse<T>(
      http.Response response, T Function(Map<String, dynamic>) fromJson) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body);
      // Handle different response formats
      List<dynamic> itemsList;
      if (data['donations'] != null) {
        // For donations
        itemsList = data['donations'] as List;
      } else if (data['messages'] != null) {
        // For messages
        itemsList = data['messages'] as List;
      } else if (data['requests'] != null) {
        // For requests
        itemsList = data['requests'] as List;
      } else if (data['users'] != null) {
        // For users
        itemsList = data['users'] as List;
      } else if (data['notifications'] != null) {
        // For notifications
        itemsList = data['notifications'] as List;
      } else if (data['conversations'] != null) {
        // For conversations
        itemsList = data['conversations'] as List;
      } else if (data is List) {
        // If data itself is a list
        itemsList = data;
      } else {
        // Default to empty list
        itemsList = [];
      }

      final items = itemsList.map((json) => fromJson(json)).toList();
      return ApiResponse.success(items);
    } else {
      final error = jsonDecode(response.body);
      return ApiResponse.error(error['message'] ?? 'Request failed');
    }
  }
}

/// Generic API response wrapper
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;

  ApiResponse._(this.success, this.data, this.error);

  factory ApiResponse.success(T data) => ApiResponse._(true, data, null);
  factory ApiResponse.error(String error) => ApiResponse._(false, null, error);
}
