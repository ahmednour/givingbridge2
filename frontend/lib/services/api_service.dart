import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' as http_parser;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../models/donation.dart';
import '../models/user.dart';
import '../models/notification_preference.dart';
import '../core/config/api_config.dart';

/// Pagination information from API
class PaginationInfo {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasMore;

  PaginationInfo({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasMore,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 0,
      hasMore: json['hasMore'] ?? false,
    );
  }
}

/// Paginated response wrapper
class PaginatedResponse<T> {
  final List<T> items;
  final PaginationInfo pagination;

  PaginatedResponse({
    required this.items,
    required this.pagination,
  });

  bool get hasMore => pagination.hasMore;
  int get currentPage => pagination.page;
  int get totalPages => pagination.totalPages;
  int get totalItems => pagination.total;
}

class ApiService {
  static String get baseUrl => ApiConfig.baseUrl;

  // Auth endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String profileEndpoint = '/auth/me';

  // Users endpoints
  static const String usersEndpoint = '/users';

  // Requests endpoints
  static const String requestsEndpoint = '/requests';

  // Retry configuration
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  /// Retry HTTP requests with exponential backoff
  static Future<http.Response> _retryRequest(
    Future<http.Response> Function() request, {
    int maxAttempts = maxRetries,
  }) async {
    int attempt = 0;

    while (attempt < maxAttempts) {
      try {
        final response = await request();

        // Retry on 5xx server errors
        if (response.statusCode >= 500 && attempt < maxAttempts - 1) {
          attempt++;
          await Future.delayed(
              retryDelay * (attempt + 1)); // Exponential backoff
          continue;
        }

        return response;
      } catch (e) {
        attempt++;
        if (attempt >= maxAttempts) {
          rethrow;
        }
        // Wait before retrying with exponential backoff
        await Future.delayed(retryDelay * attempt);
      }
    }

    throw Exception('Max retries exceeded');
  }

  // Helper method to get headers with auth token
  static Future<Map<String, String>> _getHeaders(
      {bool includeAuth = false}) async {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };

    if (includeAuth) {
      String? token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Token management
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static Future<bool> hasToken() async {
    String? token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Auth methods
  static Future<ApiResponse<AuthResult>> login(
      String email, String password) async {
    try {
      final headers = await _getHeaders();
      final response = await _retryRequest(
        () => http.post(
          Uri.parse('$baseUrl$loginEndpoint'),
          headers: headers,
          body: jsonEncode({
            'email': email,
            'password': password,
          }),
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final authResult = AuthResult.fromJson(data['data']);
        await saveToken(authResult.token);

        return ApiResponse.success(authResult);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Login failed');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  static Future<ApiResponse<AuthResult>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    String? location,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$registerEndpoint'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'role': role,
          'phone': phone,
          'location': location,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final authResult = AuthResult.fromJson(data['data']);
        await saveToken(authResult.token);

        return ApiResponse.success(authResult);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Registration failed');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  static Future<ApiResponse<User>> getProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$profileEndpoint'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = User.fromJson(data['user']);
        return ApiResponse.success(user);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to get profile');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  static Future<void> logout() async {
    await deleteToken();
  }

  // FCM token functionality removed for MVP

  // Update user profile
  static Future<ApiResponse<User>> updateProfile({
    required String userId,
    String? name,
    String? phone,
    String? location,
    String? avatarUrl,
  }) async {
    try {
      Map<String, dynamic> body = {};
      if (name != null) body['name'] = name;
      if (phone != null) body['phone'] = phone;
      if (location != null) body['location'] = location;
      if (avatarUrl != null) body['avatarUrl'] = avatarUrl;

      final response = await http.put(
        Uri.parse('$baseUrl/users/$userId'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = User.fromJson(data['user']);
        return ApiResponse.success(user);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get all users (admin only)
  static Future<ApiResponse<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to load users');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Delete user (admin only)
  static Future<ApiResponse<String>> deleteUser(String userId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/users/$userId'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['message']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to delete user');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get admin statistics
  static Future<ApiResponse<Map<String, dynamic>>> getAdminStats() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/stats'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load admin stats');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Search users for starting conversations
  static Future<ApiResponse<List<User>>> searchUsers(String query) async {
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/users/search/conversation?query=${Uri.encodeComponent(query)}'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final users =
            (data['users'] as List).map((json) => User.fromJson(json)).toList();
        return ApiResponse.success(users);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to search users');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // ========== NOTIFICATION PREFERENCES METHODS ==========

  // Get notification preferences for authenticated user
  static Future<ApiResponse<NotificationPreference>>
      getNotificationPreferences() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notification-preferences'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final preferences = NotificationPreference.fromJson(data['data']);
        return ApiResponse.success(preferences);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load notification preferences');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Update notification preferences
  static Future<ApiResponse<NotificationPreference>>
      updateNotificationPreferences(Map<String, bool> preferences) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/notification-preferences'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode(preferences),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final updatedPreferences =
            NotificationPreference.fromJson(data['data']);
        return ApiResponse.success(updatedPreferences);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to update notification preferences');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Reset notification preferences to defaults
  static Future<ApiResponse<NotificationPreference>>
      resetNotificationPreferences() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/notification-preferences/reset'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final preferences = NotificationPreference.fromJson(data['data']);
        return ApiResponse.success(preferences);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to reset notification preferences');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // ========== DONATION METHODS ==========

  // Get all donations with optional filters and pagination
  static Future<ApiResponse<PaginatedResponse<Donation>>> getDonations({
    String? category,
    String? location,
    bool? available,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      List<String> params = [];

      if (category != null) params.add('category=$category');
      if (location != null) params.add('location=$location');
      if (available != null) params.add('available=$available');
      params.add('page=$page');
      params.add('limit=$limit');

      final queryParams = '?${params.join('&')}';

      final response = await http.get(
        Uri.parse('$baseUrl/donations$queryParams'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final donations = (data['donations'] as List)
            .map((json) => Donation.fromJson(json))
            .toList();

        final pagination = PaginationInfo.fromJson(data['pagination']);

        return ApiResponse.success(
          PaginatedResponse<Donation>(
            items: donations,
            pagination: pagination,
          ),
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load donations');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get donation by ID
  static Future<ApiResponse<Donation>> getDonation(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/donations/$id'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final donation = Donation.fromJson(data['donation']);
        return ApiResponse.success(donation);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to load donation');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get my donations (for donor)
  static Future<ApiResponse<List<Donation>>> getMyDonations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/donations/user/my-donations'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final donations = (data['donations'] as List)
            .map((json) => Donation.fromJson(json))
            .toList();
        return ApiResponse.success(donations);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load your donations');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Create new donation
  static Future<ApiResponse<Donation>> createDonation({
    required String title,
    required String description,
    required String category,
    required String condition,
    required String location,
    String? imageUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/donations'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode({
          'title': title,
          'description': description,
          'category': category,
          'condition': condition,
          'location': location,
          if (imageUrl != null) 'imageUrl': imageUrl,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final donation = Donation.fromJson(data['donation']);
        return ApiResponse.success(donation);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to create donation');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Update donation
  static Future<ApiResponse<Donation>> updateDonation({
    required String id,
    String? title,
    String? description,
    String? category,
    String? condition,
    String? location,
    String? imageUrl,
    bool? isAvailable,
  }) async {
    try {
      Map<String, dynamic> body = {};
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (category != null) body['category'] = category;
      if (condition != null) body['condition'] = condition;
      if (location != null) body['location'] = location;
      if (imageUrl != null) body['imageUrl'] = imageUrl;
      if (isAvailable != null) body['isAvailable'] = isAvailable;

      final response = await http.put(
        Uri.parse('$baseUrl/donations/$id'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final donation = Donation.fromJson(data['donation']);
        return ApiResponse.success(donation);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to update donation');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Delete donation
  static Future<ApiResponse<String>> deleteDonation(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/donations/$id'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['message']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to delete donation');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // ========== REQUEST METHODS ==========

  // Get all requests (filtered by user role) with pagination
  static Future<ApiResponse<PaginatedResponse<DonationRequest>>> getRequests({
    String? donationId,
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      List<String> params = [];

      if (donationId != null) params.add('donationId=$donationId');
      if (status != null) params.add('status=$status');
      params.add('page=$page');
      params.add('limit=$limit');

      final queryParams = '?${params.join('&')}';

      final response = await http.get(
        Uri.parse('$baseUrl/requests$queryParams'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final requests = (data['requests'] as List)
            .map((json) => DonationRequest.fromJson(json))
            .toList();

        final pagination = PaginationInfo.fromJson(data['pagination']);

        return ApiResponse.success(
          PaginatedResponse<DonationRequest>(
            items: requests,
            pagination: pagination,
          ),
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to load requests');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get all requests (admin only)
  static Future<ApiResponse<Map<String, dynamic>>> getAllRequests() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/requests'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to load requests');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get my requests (as receiver)
  static Future<ApiResponse<List<DonationRequest>>> getMyRequests() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/requests/receiver/my-requests'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final requests = (data['requests'] as List)
            .map((json) => DonationRequest.fromJson(json))
            .toList();
        return ApiResponse.success(requests);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load your requests');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get incoming requests (as donor)
  static Future<ApiResponse<List<DonationRequest>>>
      getIncomingRequests() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/requests/donor/incoming-requests'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final requests = (data['requests'] as List)
            .map((json) => DonationRequest.fromJson(json))
            .toList();
        return ApiResponse.success(requests);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load incoming requests');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Create donation request
  static Future<ApiResponse<DonationRequest>> createRequest({
    required String donationId,
    String? message,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/requests'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode({
          'donationId': int.parse(donationId),
          if (message != null && message.isNotEmpty) 'message': message,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final request = DonationRequest.fromJson(data['request']);
        return ApiResponse.success(request);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to create request');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Update request status
  static Future<ApiResponse<DonationRequest>> updateRequestStatus({
    required String requestId,
    required String status,
    String? responseMessage,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/requests/$requestId/status'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode({
          'status': status,
          if (responseMessage != null && responseMessage.isNotEmpty)
            'responseMessage': responseMessage,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final request = DonationRequest.fromJson(data['request']);
        return ApiResponse.success(request);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to update request');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Delete request
  static Future<ApiResponse<String>> deleteRequest(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/requests/$id'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['message']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to delete request');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Approve request (convenience method)
  static Future<ApiResponse<DonationRequest>> approveRequest(
      int requestId) async {
    return updateRequestStatus(
      requestId: requestId.toString(),
      status: 'approved',
    );
  }

  // Decline request (convenience method)
  static Future<ApiResponse<DonationRequest>> declineRequest(
      int requestId) async {
    return updateRequestStatus(
      requestId: requestId.toString(),
      status: 'declined',
    );
  }

  // ========== MESSAGE METHODS ==========

  // Get all conversations
  static Future<ApiResponse<List<Conversation>>> getConversations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/conversations'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final conversations = (data['conversations'] as List)
            .map((json) => Conversation.fromJson(json))
            .toList();
        return ApiResponse.success(conversations);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load conversations');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get messages in a conversation
  static Future<ApiResponse<List<ChatMessage>>> getMessages({
    required String userId,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/messages/conversation/$userId?page=$page&limit=$limit'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final messages = (data['messages'] as List)
            .map((json) => ChatMessage.fromJson(json))
            .toList();
        return ApiResponse.success(messages);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to load messages');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Send a message
  static Future<ApiResponse<ChatMessage>> sendMessage({
    required String receiverId,
    required String content,
    String? donationId,
    String? requestId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/messages'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode({
          'receiverId': int.parse(receiverId),
          'content': content,
          if (donationId != null) 'donationId': int.parse(donationId),
          if (requestId != null) 'requestId': int.parse(requestId),
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final message = ChatMessage.fromJson(data['data']);
        return ApiResponse.success(message);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to send message');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Mark message as read
  static Future<ApiResponse<String>> markMessageAsRead(String messageId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/messages/$messageId/read'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['message']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to mark message as read');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get unread message count
  static Future<ApiResponse<int>> getUnreadMessageCount() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/unread-count'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['unreadCount']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to get unread count');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Archive a conversation
  static Future<ApiResponse<String>> archiveConversation(int userId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/messages/conversation/$userId/archive'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['message']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to archive conversation');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Unarchive a conversation
  static Future<ApiResponse<String>> unarchiveConversation(int userId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/messages/conversation/$userId/unarchive'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['message']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to unarchive conversation');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get archived conversations
  static Future<ApiResponse<List<dynamic>>> getArchivedConversations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/conversations/archived'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
            List<Map<String, dynamic>>.from(data['conversations']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load archived conversations');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // ========== USER SAFETY METHODS REMOVED FOR MVP ==========
  // User blocking, reporting, and verification features removed for MVP simplification

  // ========== AVATAR UPLOAD METHODS ==========

  // Upload user avatar (web-compatible using XFile)
  static Future<ApiResponse<User>> uploadAvatar(XFile imageFile) async {
    try {
      final token = await getToken();
      if (token == null) {
        return ApiResponse.error('Not authenticated');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/users/avatar'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      // Use fromBytes for web compatibility with explicit MIME type
      final bytes = await imageFile.readAsBytes();
      final mimeType =
          imageFile.mimeType ?? _getMimeTypeFromExtension(imageFile.name);
      request.files.add(
        http.MultipartFile.fromBytes(
          'avatar',
          bytes,
          filename: imageFile.name,
          contentType: http_parser.MediaType.parse(mimeType),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = User.fromJson(data['user']);
        return ApiResponse.success(user);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to upload avatar');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // ========== IMAGE UPLOAD METHODS ==========

  // Upload image (web-compatible using XFile)
  static Future<ApiResponse<Map<String, dynamic>>> uploadImage(
      XFile imageFile) async {
    try {
      final token = await getToken();
      if (token == null) {
        return ApiResponse.error('Not authenticated');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload/image'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      // Use fromBytes for web compatibility with explicit MIME type
      final bytes = await imageFile.readAsBytes();
      final mimeType =
          imageFile.mimeType ?? _getMimeTypeFromExtension(imageFile.name);
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: imageFile.name,
          contentType: http_parser.MediaType.parse(mimeType),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['data']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to upload image');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Delete user avatar
  static Future<ApiResponse<User>> deleteAvatar() async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/users/avatar'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = User.fromJson(data['user']);
        return ApiResponse.success(user);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to delete avatar');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // ========== ACTIVITY LOG METHODS REMOVED FOR MVP ==========
  // Activity logging and monitoring features removed for MVP simplification

  // Get rating by request ID
  static Future<ApiResponse<dynamic>> getRatingByRequest(int requestId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/ratings/request/$requestId'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['rating']);
      } else if (response.statusCode == 404) {
        // No rating found
        return ApiResponse.error('Rating not found');
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to get rating');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get blocked users
  static Future<ApiResponse<List<User>>> getBlockedUsers() async {
    try {
      final token = await getToken();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/users/blocked'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final users =
            (data['users'] as List).map((user) => User.fromJson(user)).toList();
        return ApiResponse.success(users);
      } else {
        final error = json.decode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to get blocked users');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Block user
  static Future<ApiResponse<String>> blockUser(String userId,
      {String? reason}) async {
    try {
      final token = await getToken();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/users/$userId/block'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: reason != null ? json.encode({'reason': reason}) : null,
      );

      if (response.statusCode == 200) {
        return ApiResponse.success('User blocked successfully');
      } else {
        final error = json.decode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to block user');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Report user
  static Future<ApiResponse<String>> reportUser({
    required String userId,
    required String reason,
    String? description,
  }) async {
    try {
      final token = await getToken();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/users/$userId/report'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'reason': reason,
          'description': description,
        }),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success('User reported successfully');
      } else {
        final error = json.decode(response.body);
        return ApiResponse.error(error['message'] ?? 'Failed to report user');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // ========== ADMIN DONATION APPROVAL METHODS ==========

  /// Get pending donations (admin only)
  static Future<ApiResponse<PaginatedResponse<Donation>>> getPendingDonations({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/donations/admin/pending?page=$page&limit=$limit'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final donations = (data['donations'] as List)
            .map((json) => Donation.fromJson(json))
            .toList();

        final pagination = PaginationInfo.fromJson(data['pagination']);

        return ApiResponse.success(
          PaginatedResponse<Donation>(
            items: donations,
            pagination: pagination,
          ),
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to load pending donations');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  /// Approve donation (admin only)
  static Future<ApiResponse<Donation>> approveDonation(int donationId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/donations/$donationId/approve'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode({}), // Send empty JSON body
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final donation = Donation.fromJson(data['donation']);
        return ApiResponse.success(donation);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to approve donation');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  /// Reject donation (admin only)
  static Future<ApiResponse<Donation>> rejectDonation(
    int donationId,
    String reason,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/donations/$donationId/reject'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode({'reason': reason}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final donation = Donation.fromJson(data['donation']);
        return ApiResponse.success(donation);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to reject donation');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  /// Get pending donations count (admin only)
  static Future<ApiResponse<int>> getPendingDonationsCount() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/donations/pending/count'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data['count'] ?? 0);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.error(
            error['message'] ?? 'Failed to get pending count');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  /// Helper method to get MIME type from file extension
  static String _getMimeTypeFromExtension(String filename) {
    final extension = filename.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'application/octet-stream';
    }
  }
}

// ========== API RESPONSE WRAPPER ==========

class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;

  ApiResponse({
    required this.success,
    this.data,
    this.error,
  });

  factory ApiResponse.success(T data) {
    return ApiResponse(
      success: true,
      data: data,
    );
  }

  factory ApiResponse.error(String error) {
    return ApiResponse(
      success: false,
      error: error,
    );
  }
}

class AuthResult {
  final String message;
  final User user;
  final String token;

  AuthResult({
    required this.message,
    required this.user,
    required this.token,
  });

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    // Handle both direct response and nested data structure
    final data = json['data'] ?? json;
    final message = json['message'] ?? data['message'] ?? 'Success';

    return AuthResult(
      message: message,
      user: User.fromJson(data['user']),
      token: data['token'],
    );
  }
}

class DonationRequest {
  final int id;
  final int donationId;
  final int donorId;
  final String donorName;
  final int receiverId;
  final String receiverName;
  final String receiverEmail;
  final String? receiverPhone;
  final String? message;
  final String status;
  final String? responseMessage;
  final String createdAt;
  final String updatedAt;
  final String? respondedAt;

  DonationRequest({
    required this.id,
    required this.donationId,
    required this.donorId,
    required this.donorName,
    required this.receiverId,
    required this.receiverName,
    required this.receiverEmail,
    this.receiverPhone,
    this.message,
    required this.status,
    this.responseMessage,
    required this.createdAt,
    required this.updatedAt,
    this.respondedAt,
  });

  factory DonationRequest.fromJson(Map<String, dynamic> json) {
    return DonationRequest(
      id: json['id'],
      donationId: json['donationId'],
      donorId: json['donorId'],
      donorName: json['donorName'],
      receiverId: json['receiverId'],
      receiverName: json['receiverName'],
      receiverEmail: json['receiverEmail'],
      receiverPhone: json['receiverPhone'],
      message: json['message'],
      status: json['status'],
      responseMessage: json['responseMessage'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      respondedAt: json['respondedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donationId': donationId,
      'donorId': donorId,
      'donorName': donorName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'receiverEmail': receiverEmail,
      'receiverPhone': receiverPhone,
      'message': message,
      'status': status,
      'responseMessage': responseMessage,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'respondedAt': respondedAt,
    };
  }

  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'approved':
        return 'Approved';
      case 'declined':
        return 'Declined';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'declined':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isDeclined => status == 'declined';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
}

class ChatMessage {
  final int id;
  final int senderId;
  final String senderName;
  final int receiverId;
  final String receiverName;
  final int? donationId;
  final int? requestId;
  final String content;
  final bool isRead;
  final String createdAt;
  final String updatedAt;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    this.donationId,
    this.requestId,
    required this.content,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      senderId: json['senderId'] ?? json['sender_id'],
      senderName: json['senderName'] ?? json['sender_name'],
      receiverId: json['receiverId'] ?? json['receiver_id'],
      receiverName: json['receiverName'] ?? json['receiver_name'],
      donationId: json['donationId'] ?? json['donation_id'],
      requestId: json['requestId'] ?? json['request_id'],
      content: json['content'],
      isRead: json['isRead'] ?? json['is_read'],
      createdAt: json['createdAt'] ?? json['created_at'] ?? json['createdAt'],
      updatedAt: json['updatedAt'] ?? json['updated_at'] ?? json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'donationId': donationId,
      'requestId': requestId,
      'content': content,
      'isRead': isRead,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class Conversation {
  final int userId;
  final String userName;
  final ChatMessage? lastMessage;
  final int unreadCount;
  final int? donationId;
  final int? requestId;
  final String? avatarUrl;

  Conversation({
    required this.userId,
    required this.userName,
    this.lastMessage,
    this.unreadCount = 0,
    this.donationId,
    this.requestId,
    this.avatarUrl,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      userId: json['userId'],
      userName: json['userName'],
      lastMessage: json['lastMessage'] != null
          ? ChatMessage.fromJson(json['lastMessage'])
          : null,
      unreadCount: json['unreadCount'] ?? 0,
      donationId: json['donationId'],
      requestId: json['requestId'],
      avatarUrl: json['avatarUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount,
      'donationId': donationId,
      'requestId': requestId,
      'avatarUrl': avatarUrl,
    };
  }

  // Helper getters for UI
  String get id => userId.toString();
  String get displayTitle => userName;
  bool get hasUnreadMessages => unreadCount > 0;
  String? get lastMessageContent {
    try {
      return lastMessage?.content.toString();
    } catch (e) {
      return null;
    }
  }

  int? get lastMessageSenderId => lastMessage?.senderId;
  bool get isDonationRelated => donationId != null;
  bool get isRequestRelated => requestId != null;

  // Additional getters for compatibility
  String get otherParticipantId => userId.toString();
  String get otherParticipantName => userName;

  DateTime? get lastMessageDateTime {
    if (lastMessage == null) return null;
    try {
      return DateTime.parse(lastMessage!.createdAt);
    } catch (e) {
      return null;
    }
  }

  DateTime get updatedAtDateTime {
    return lastMessageDateTime ?? DateTime.now();
  }

  String get timeAgo {
    if (lastMessage == null) return '';
    try {
      final now = DateTime.now();
      final messageTime = DateTime.parse(lastMessage!.createdAt);
      final difference = now.difference(messageTime);

      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return '';
    }
  }
}
