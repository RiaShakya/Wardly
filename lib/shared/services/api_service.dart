
import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/notification_model.dart';

class ApiService {
  // Android emulator accesses your computer through 10.0.2.2.
  static const String baseUrl = 'http://10.0.2.2:5000';

  // Get the currently logged-in user's Firebase ID token.
  static Future<String> _getToken() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('Unable to retrieve authentication token.');
    }

    return token;
  }

  // Common headers for protected API requests.
  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> registerOfficerProfile({
    required String fullName,
    required String officerId,
    required String phone,
    required String municipality,
    required String wardNumber,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/users/register-officer-profile'),
      headers: await _headers(),
      body: jsonEncode({
        'fullName': fullName,
        'officerId': officerId,
        'phone': phone,
        'municipality': municipality,
        'wardNumber': wardNumber,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 && data['success'] == true) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Officer registration failed.',
    );
  }




// ----------------------------------------------------
// ADMIN: GET USERS BY ROLE
// ----------------------------------------------------

  static Future<List<dynamic>> getAdminUsers({
    required String role,
  }) async {
    final headers = await _headers();

    final uri = Uri.parse(
      '$baseUrl/api/users/admin/users',
    ).replace(
      queryParameters: {'role': role},
    );

    final response = await http.get(
      uri,
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return List<dynamic>.from(data['users'] ?? []);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve users.',
    );
  }


// ----------------------------------------------------
// ADMIN: APPROVE OR REVOKE OFFICER APPROVAL
// ----------------------------------------------------

  static Future<void> updateOfficerApproval({
    required String firebaseUID,
    required bool approved,
  }) async {
    final headers = await _headers();

    final response = await http.patch(
      Uri.parse(
        '$baseUrl/api/users/admin/officers/$firebaseUID/approval',
      ),
      headers: headers,
      body: jsonEncode({
        'approved': approved,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(
      data['message'] ?? 'Unable to update officer approval.',
    );
  }

  // ====================================================
// ADMIN: GET ALL WORKERS
// ====================================================

  static Future<List<dynamic>> getAdminWorkers() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/workers/admin/workers'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return List<dynamic>.from(data['workers'] ?? []);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve workers.',
    );
  }

  // ==================================================
// ADMIN: CREATE WORKER
// ==================================================

  static Future<Map<String, dynamic>> createWorker({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String municipality,
    required String wardNumber,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/workers/admin/workers'),
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
        'phone': phone,
        'municipality': municipality,
        'wardNumber': wardNumber,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 && data['success'] == true) {
      return Map<String, dynamic>.from(data['worker']);
    }

    throw Exception(
      data['message'] ?? 'Unable to create worker account.',
    );
  }


// ====================================================
// ADMIN: ACTIVATE / DEACTIVATE WORKER
// ====================================================

  static Future<void> updateWorkerStatus({
    required String workerId,
    required bool isActive,
  }) async {
    final headers = await _headers();

    final response = await http.patch(
      Uri.parse(
        '$baseUrl/api/workers/admin/workers/$workerId/status',
      ),
      headers: headers,
      body: jsonEncode({
        'isActive': isActive,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(
      data['message'] ?? 'Unable to update worker status.',
    );
  }

  // ----------------------------------------------------
  // LOCATIONS
  // ----------------------------------------------------

  // Retrieve municipalities and their wards.
  static Future<List<dynamic>> getMunicipalities() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/locations/municipalities'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['municipalities'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Unable to load municipalities.',
    );
  }


  // ==================================================
  // ADMIN: MUNICIPALITY MANAGEMENT
  // ==================================================

  // Retrieve all municipalities and their wards.
  static Future<List<dynamic>> getAdminMunicipalities() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/locations/municipalities'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return List<dynamic>.from(data['municipalities'] ?? []);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve municipalities.',
    );
  }

  // Create a municipality with its wards.
  static Future<void> createMunicipality({
    required String name,
    required List<String> wards,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/locations/municipalities'),
      headers: headers,
      body: jsonEncode({
        'name': name.trim(),
        'wards': wards,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 && data['success'] == true) {
      return;
    }

    throw Exception(
      data['message'] ?? 'Unable to create municipality.',
    );
  }

  // Update a municipality and its wards.
  static Future<void> updateMunicipality({
    required String id,
    required String name,
    required List<String> wards,
  }) async {
    final headers = await _headers();

    final response = await http.put(
      Uri.parse('$baseUrl/api/locations/municipalities/$id'),
      headers: headers,
      body: jsonEncode({
        'name': name.trim(),
        'wards': wards,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(
      data['message'] ?? 'Unable to update municipality.',
    );
  }

  // Delete a municipality.
  static Future<void> deleteMunicipality(String id) async {
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$baseUrl/api/locations/municipalities/$id'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(
      data['message'] ?? 'Unable to delete municipality.',
    );
  }


  // ===============================
  // ADMIN CATEGORY API
  // ===============================

  // Get all project categories
  static Future<List<Map<String, dynamic>>> getAdminCategories() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/categories'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return List<Map<String, dynamic>>.from(data['categories']);
    }

    throw Exception(data['message'] ?? 'Failed to load categories.');
  }

  // Create a category
  static Future<void> createCategory(String name) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/categories'),
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'name': name.trim()}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 201 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to create category.');
    }
  }

  // Update a category
  static Future<void> updateCategory(int id, String name) async {
    final headers = await _headers();

    final response = await http.put(
      Uri.parse('$baseUrl/api/categories/$id'),
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'name': name.trim()}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to update category.');
    }
  }

  // Delete a category
  static Future<void> deleteCategory(int id) async {
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$baseUrl/api/categories/$id'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to delete category.');
    }
  }


  // ----------------------------------------------------
  // CITIZEN PROFILE
  // ----------------------------------------------------

  // Register Citizen profile in SQL Server.
  static Future<Map<String, dynamic>> registerProfile({
    required String fullName,
    required String phone,
    required String municipality,
    required String wardNumber,
    String? address,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/users/register-profile'),
      headers: headers,
      body: jsonEncode({
        'fullName': fullName,
        'phone': phone,
        'municipality': municipality,
        'wardNumber': wardNumber,
        'address': address ??
            '$municipality, Ward No. $wardNumber',
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Unable to save your profile.',
    );
  }

  // Retrieve the currently logged-in user's SQL profile.
  static Future<Map<String, dynamic>> getMyProfile() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/users/me'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve your profile.',
    );
  }

  // Update the currently logged-in user's SQL profile.
  static Future<Map<String, dynamic>> updateMyProfile({
    String? fullName,
    String? phone,
    String? municipality,
    String? wardNumber,
    String? address,
  }) async {
    final headers = await _headers();

    final Map<String, dynamic> body = {};

    if (fullName != null) body['fullName'] = fullName;
    if (phone != null) body['phone'] = phone;
    if (municipality != null) body['municipality'] = municipality;
    if (wardNumber != null) body['wardNumber'] = wardNumber;
    if (address != null) body['address'] = address;

    final response = await http.put(
      Uri.parse('$baseUrl/api/users/me'),
      headers: headers,
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Unable to update your profile.',
    );
  }

  // ----------------------------------------------------
  // AUTHENTICATION
  // ----------------------------------------------------

  // Test backend authentication.
  static Future<Map<String, dynamic>> checkAuthentication() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/me'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Backend authentication failed.',
    );
  }

  // ----------------------------------------------------
  // CITIZEN REPORTS
  // ----------------------------------------------------

  // Submit a new report to SQL Server through the backend.
  static Future<Map<String, dynamic>> createReport({
    required String title,
    required String category,
    required String description,
    required String location,
    required String municipality,
    required String wardNumber,
    String? imageUrl,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/reports'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'category': category,
        'description': description,
        'location': location,
        'municipality': municipality,
        'wardNumber': wardNumber,
        'imageUrl': imageUrl,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Unable to submit your report.',
    );
  }

  // Retrieve reports belonging to the currently logged-in citizen.
  static Future<List<dynamic>> getMyReports() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/reports/my'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['reports'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve your reports.',
    );
  }

  // ----------------------------------------------------
  // OFFICER REPORTS
  // ----------------------------------------------------

  // Retrieve reports belonging to the logged-in Officer's ward.
  static Future<List<dynamic>> getOfficerReports() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/reports/officer'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['reports'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve ward reports.',
    );
  }

  // ----------------------------------------------------
// ADMIN REPORTS
// ----------------------------------------------------

// Retrieve all reports across every municipality and ward.
// Admin access is verified by the backend.
  static Future<List<dynamic>> getAdminReports() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/reports/admin'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['reports'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve all reports.',
    );
  }

  // Retrieve the details of one report.
  static Future<Map<String, dynamic>> getReportDetails(
      int reportId,
      ) async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/reports/$reportId'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['report']);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve report details.',
    );
  }

  // Update report status and Officer remarks.
  static Future<Map<String, dynamic>> updateReportStatus({
    required int reportId,
    required String status,
    String? officerRemarks,
    String? workerId,
  }) async {
    final headers = await _headers();

    final response = await http.put(
      Uri.parse('$baseUrl/api/reports/$reportId/status'),
      headers: headers,
      body: jsonEncode({
        'status': status,
        'officerRemarks': officerRemarks,
        'workerId': workerId,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['report']);
    }

    throw Exception(
      data['message'] ?? 'Unable to save report changes.',
    );
  }


  // ----------------------------------------------------
  // OFFICER: VERIFY WORKER COMPLETION
  // ----------------------------------------------------

  static Future<Map<String, dynamic>> verifyWorkerTask({
    required int reportId,
  }) async {
    final headers = await _headers();

    final response = await http.put(
      Uri.parse('$baseUrl/api/reports/$reportId/verify'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['report']);
    }

    throw Exception(
      data['message'] ?? 'Unable to verify completed work.',
    );
  }

  // ----------------------------------------------------
  // OFFICER: REQUEST WORKER TO DO THE WORK AGAIN
  // ----------------------------------------------------

  static Future<Map<String, dynamic>> requestWorkerRework({
    required int reportId,
    required String reason,
  }) async {
    final headers = await _headers();

    final response = await http.put(
      Uri.parse('$baseUrl/api/reports/$reportId/request-rework'),
      headers: headers,
      body: jsonEncode({
        'reason': reason,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['report']);
    }

    throw Exception(
      data['message'] ?? 'Unable to request rework.',
    );
  }



  // ----------------------------------------------------
  // NOTIFICATIONS
  // ----------------------------------------------------

  // Retrieve notifications for the logged-in user.
  static Future<List<NotificationModel>> getNotifications() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/notifications'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final List<dynamic> notifications = data['notifications'];

      return notifications
          .map((item) => NotificationModel.fromJson(item))
          .toList();
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve notifications.',
    );
  }

  // Retrieve the unread notification count.
  static Future<int> getUnreadNotificationCount() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/notifications/unread-count'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return int.tryParse(data['unreadCount'].toString()) ?? 0;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve unread notification count.',
    );
  }

  // Mark one notification as read.
  static Future<void> markNotificationAsRead(int notificationId) async {
    final headers = await _headers();

    final response = await http.patch(
      Uri.parse('$baseUrl/api/notifications/$notificationId/read'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(
      data['message'] ?? 'Unable to mark notification as read.',
    );
  }

  // Mark all notifications as read.
  static Future<void> markAllNotificationsAsRead() async {
    final headers = await _headers();

    final response = await http.patch(
      Uri.parse('$baseUrl/api/notifications/read-all'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(
      data['message'] ?? 'Unable to mark all notifications as read.',
    );
  }


  // ----------------------------------------------------
  // WORKER MANAGEMENT
  // ----------------------------------------------------

  // Retrieve Workers belonging to the logged-in Officer's ward.
  static Future<List<dynamic>> getAvailableWorkers() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/workers/available'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['workers'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve available Workers.',
    );
  }

  // Assign a report to a Worker.
  static Future<Map<String, dynamic>> assignReportToWorker({
    required int reportId,
    required String workerId,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/workers/assign'),
      headers: headers,
      body: jsonEncode({
        'reportId': reportId,
        'workerId': workerId,
      }),
    );

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 ||
        response.statusCode == 201) &&
        data['success'] == true) {
      return Map<String, dynamic>.from(data['task']);
    }

    throw Exception(
      data['message'] ?? 'Unable to assign the report to the Worker.',
    );
  }

  // Retrieve tasks assigned to the currently logged-in Worker.
  static Future<List<dynamic>> getMyWorkerTasks() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/workers/my-tasks'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['tasks'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve your assigned tasks.',
    );
  }

  // Retrieve details of one task assigned to the Worker.
  static Future<Map<String, dynamic>> getWorkerTaskDetails(
      int taskId,
      ) async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/workers/task/$taskId'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['task']);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve task details.',
    );
  }

  // Update Worker task status and completion information.

  static Future<Map<String, dynamic>> updateWorkerTaskStatus({
    required int taskId,
    required String status,
    String? completionNotes,
    String? completionImageUrl,
  }) async {
    final headers = await _headers();

    final url = Uri.parse(
      '$baseUrl/api/workers/task/$taskId/status',
    );

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode({
        'status': status,
        'completionNotes': completionNotes,
        'completionImageUrl': completionImageUrl,
      }),
    );

    // TEMPORARY DEBUGGING
    debugPrint('========== WORKER TASK UPDATE ==========');
    debugPrint('URL: $url');
    debugPrint('Task ID: $taskId');
    debugPrint('Status sent: $status');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('Response: ${response.body}');
    debugPrint('========================================');

    final dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Server returned an invalid response: ${response.body}',
      );
    }

    if (decoded is Map &&
        response.statusCode == 200 &&
        decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['task']);
    }

    final message = decoded is Map
        ? decoded['message']?.toString()
        : null;

    throw Exception(
      message ?? 'HTTP ${response.statusCode}: ${response.body}',
    );
  }

// GET PUBLISHED NOTICES FOR THE LOGGED-IN CITIZEN
  static Future<List<dynamic>> getCitizenNotices() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/notices'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['notices'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve notices.',
    );
  }

// GET OFFICER NOTICES
  static Future<List<dynamic>> getOfficerNotices() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/notices/officer'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['notices'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve notices.',
    );
  }

// CREATE NOTICE
  static Future<void> createNotice({
    required String title,
    required String message,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/notices'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'message': message,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 201 || data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Unable to publish notice.',
      );
    }
  }

// UPDATE NOTICE
  static Future<void> updateNotice({
    required String id,
    required String title,
    required String message,
  }) async {
    final headers = await _headers();

    final response = await http.put(
      Uri.parse('$baseUrl/api/notices/$id'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'message': message,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Unable to update notice.',
      );
    }
  }

// DELETE NOTICE
  static Future<void> deleteNotice(String id) async {
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$baseUrl/api/notices/$id'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Unable to delete notice.',
      );
    }
  }

  // PERMANENT WORKER TEAM ASSIGNMENT

  static Future<List<dynamic>> getOfficerTeamWorkers() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/workers/team'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['workers'] as List<dynamic>;
    }

    throw Exception(data['message'] ?? 'Unable to load team workers.');
  }

// ASSIGN WORKER TO OFFICER
  static Future<void> assignWorkerToOfficer({
    required String workerId,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/workers/team/assign'),
      headers: headers,
      body: jsonEncode({'workerId': workerId}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(data['message'] ?? 'Unable to assign worker.');
  }

// REMOVE WORKER FROM OFFICER TEAM
  static Future<void> unassignWorkerFromOfficer({
    required String workerId,
  }) async {
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$baseUrl/api/workers/team/$workerId'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(data['message'] ?? 'Unable to remove worker.');
  }


// ----------------------------------------------------
// ADMIN DASHBOARD
// ----------------------------------------------------

  static Future<Map<String, dynamic>> getAdminDashboard({
    String municipality = 'all',
    String ward = 'all',
  }) async {
    final headers = await _headers();

    final uri = Uri.parse(
      '$baseUrl/api/users/admin/dashboard',
    ).replace(
      queryParameters: {
        'municipality': municipality,
        'ward': ward,
      },
    );

    final response = await http.get(
      uri,
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Unable to load admin dashboard.',
    );
  }


  // ==================================================
  // ADMIN: PROJECT MANAGEMENT
  // ==================================================

  // Retrieve all projects from SQL Server.
  static Future<List<dynamic>> getAdminProjects() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/projects'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        data['success'] == true) {
      return List<dynamic>.from(data['projects'] ?? []);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve projects.',
    );
  }


// ==========================================
// ADMIN NOTICE MANAGEMENT
// ==========================================

  static Future<List<dynamic>> getAdminNotices() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/notices/admin'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return List<dynamic>.from(data['notices'] ?? []);
    }

    throw Exception(data['message'] ?? 'Unable to retrieve notices.');
  }

  static Future<void> createAdminNotice({
    required String title,
    required String message,
    required String municipality,
    String? wardNumber,
    required bool published,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/notices/admin'),
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'message': message,
        'municipality': municipality,
        'wardNumber': wardNumber,
        'published': published,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 201 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Unable to create notice.');
    }
  }

  static Future<void> updateAdminNotice({
    required int noticeId,
    required String title,
    required String message,
    required String municipality,
    String? wardNumber,
    required bool published,
  }) async {
    final headers = await _headers();

    final response = await http.put(
      Uri.parse('$baseUrl/api/notices/admin/$noticeId'),
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'message': message,
        'municipality': municipality,
        'wardNumber': wardNumber,
        'published': published,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Unable to update notice.');
    }
  }

  static Future<void> deleteAdminNotice(int noticeId) async {
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$baseUrl/api/notices/admin/$noticeId'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Unable to delete notice.');
    }
  }


  // ==================================================
  // OFFICER: PROJECT MANAGEMENT
  // ==================================================

  // Get projects belonging only to the logged-in
  // officer's approved municipality and ward.
  static Future<List<dynamic>> getOfficerProjects() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/projects/officer'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return List<dynamic>.from(data['projects'] ?? []);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve ward projects.',
    );
  }

  // Create a project in the officer's assigned ward.
  static Future<Map<String, dynamic>> createOfficerProject({
    required String name,
    required String category,
    required String location,
    String? description,
    String? budget,
    required int progress,
    required String status,
    DateTime? startDate,
    DateTime? endDate,
    String? imageURL,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$baseUrl/api/projects/officer'),
      headers: headers,
      body: jsonEncode({
        'name': name.trim(),
        'category': category.trim(),
        'location': location.trim(),
        'description': description,
        'budget': budget == null || budget.trim().isEmpty
            ? null
            : double.tryParse(budget.trim()),
        'progress': progress,
        'status': status,
        'startDate': startDate?.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'imageURL': imageURL,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 && data['success'] == true) {
      return Map<String, dynamic>.from(data['project']);
    }

    throw Exception(
      data['message'] ?? 'Unable to create project.',
    );
  }

  // Update a project belonging to the officer's ward.
  static Future<Map<String, dynamic>> updateOfficerProject({
    required int projectId,
    required String name,
    required String category,
    required String location,
    String? description,
    String? budget,
    required int progress,
    required String status,
    DateTime? startDate,
    DateTime? endDate,
    String? imageURL,
  }) async {
    final headers = await _headers();

    final response = await http.put(
      Uri.parse('$baseUrl/api/projects/officer/$projectId'),
      headers: headers,
      body: jsonEncode({
        'name': name.trim(),
        'category': category.trim(),
        'location': location.trim(),
        'description': description,
        'budget': budget == null || budget.trim().isEmpty
            ? null
            : double.tryParse(budget.trim()),
        'progress': progress,
        'status': status,
        'startDate': startDate?.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'imageURL': imageURL,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['project']);
    }

    throw Exception(
      data['message'] ?? 'Unable to update project.',
    );
  }

  // Delete a project belonging to the officer's ward.
  static Future<void> deleteOfficerProject(int projectId) async {
    final headers = await _headers();

    final response = await http.delete(
      Uri.parse('$baseUrl/api/projects/officer/$projectId'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(
      data['message'] ?? 'Unable to delete project.',
    );
  }

  // ==================================================
  // PROJECT CATEGORIES: ADMIN AND APPROVED OFFICER
  // ==================================================

  static Future<List<Map<String, dynamic>>>
  getProjectCategories() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/api/categories'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return List<Map<String, dynamic>>.from(
        data['categories'] ?? [],
      );
    }

    throw Exception(
      data['message'] ?? 'Unable to load project categories.',
    );
  }


}
