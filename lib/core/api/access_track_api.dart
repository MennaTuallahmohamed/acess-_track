import 'package:access_track/core/api/api_response.dart';
import 'package:access_track/core/auth/auth_token.dart';
import 'package:dio/dio.dart';

/// Mobile technician API (`/auth/login`, `/dashboard/technician`, …).
class AccessTrackApi {
  AccessTrackApi(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> login({
    required String emailOrUsername,
    required String password,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'emailOrUsername': emailOrUsername, 'password': password},
    );
    final data = unwrapMap(r.data);
    if (data == null) {
      throw Exception(errorMessage(r.data) ?? 'Login failed');
    }
    final token = data['accessToken'] as String?;
    if (token != null && token.isNotEmpty) {
      await AuthToken.save(token);
    }
    return data;
  }

  Future<void> logout() => AuthToken.clear();

  Future<Map<String, dynamic>> fetchTechnicianDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/dashboard/technician');
    final data = unwrapMap(r.data);
    if (data == null) {
      throw Exception(errorMessage(r.data) ?? 'Dashboard failed');
    }
    return data;
  }

  Future<Map<String, dynamic>> lookupDevice(String code) async {
    final encoded = Uri.encodeComponent(code.trim());
    final r = await _dio.get<Map<String, dynamic>>('/devices/lookup/$encoded');
    final data = unwrapMap(r.data);
    if (data == null) {
      throw Exception(errorMessage(r.data) ?? 'Device not found');
    }
    return data;
  }

  /// Returns created inspection payload including `reportNumber`.
  Future<Map<String, dynamic>> createInspection({
    required int deviceId,
    required int technicianId,
    int? taskId,
    required String inspectionStatus,
    String? issueReason,
    String? notes,
    double? latitude,
    double? longitude,
    String? locationText,
    DateTime? inspectedAt,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/inspections',
      data: {
        'deviceId': deviceId,
        'technicianId': technicianId,
        if (taskId != null) 'taskId': taskId,
        'inspectionStatus': inspectionStatus,
        if (issueReason != null && issueReason.isNotEmpty) 'issueReason': issueReason,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (locationText != null && locationText.isNotEmpty) 'locationText': locationText,
        if (inspectedAt != null) 'inspectedAt': inspectedAt.toUtc().toIso8601String(),
      },
    );
    final data = unwrapMap(r.data);
    if (data == null) {
      throw Exception(errorMessage(r.data) ?? 'Create inspection failed');
    }
    return data;
  }

  Future<void> uploadInspectionImage({
    required int inspectionId,
    required String filePath,
    String imageType = 'inspection',
  }) async {
    final form = FormData.fromMap({
      'inspectionId': inspectionId,
      'imageType': imageType,
      'image': await MultipartFile.fromFile(filePath),
    });
    final r = await _dio.post<Map<String, dynamic>>(
      '/inspection-images',
      data: form,
      options: Options(contentType: 'multipart/form-data'),
    );
    if (unwrapMap(r.data) == null) {
      throw Exception(errorMessage(r.data) ?? 'Image upload failed');
    }
  }

  Future<List<dynamic>> fetchMyHistory() async {
    final r = await _dio.get<Map<String, dynamic>>('/inspections/my-history');
    final list = unwrapList(r.data);
    if (list == null) {
      throw Exception(errorMessage(r.data) ?? 'History failed');
    }
    return list;
  }

  Future<Map<String, dynamic>> fetchMe() async {
    final r = await _dio.get<Map<String, dynamic>>('/users/me');
    final data = unwrapMap(r.data);
    if (data == null) {
      throw Exception(errorMessage(r.data) ?? 'Profile failed');
    }
    return data;
  }

  Future<List<dynamic>> fetchMyNotifications() async {
    final r = await _dio.get<Map<String, dynamic>>('/notifications/my-notifications');
    final list = unwrapList(r.data);
    if (list == null) {
      throw Exception(errorMessage(r.data) ?? 'Notifications failed');
    }
    return list;
  }

  Future<void> pingHealth() async {
    await _dio.get<Map<String, dynamic>>('/health');
  }
}
