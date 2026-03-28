import 'package:hive/hive.dart';

// ═══════════════════════════════════════════════════════
//  USER MODEL
// ═══════════════════════════════════════════════════════
class UserModel {
  final String id;
  final String employeeId;
  final String name;
  final String role;
  final String region;
  final String? avatarUrl;
  final int totalInspections;
  final int monthInspections;
  final double completionRate;
  final String token;

  const UserModel({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.role,
    required this.region,
    this.avatarUrl,
    this.totalInspections = 0,
    this.monthInspections = 0,
    this.completionRate = 0.0,
    required this.token,
  });

  String get displayRole {
    switch (role) {
      case 'supervisor': return 'مفتش أول';
      case 'technician': return 'مفتش';
      case 'admin':      return 'مدير النظام';
      case 'military':   return 'ضابط مراجعة';
      default:           return 'مفتش';
    }
  }

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    employeeId: json['employee_id'] as String,
    name: json['name'] as String,
    role: json['role'] as String,
    region: json['region'] as String,
    avatarUrl: json['avatar_url'] as String?,
    totalInspections: json['total_inspections'] as int? ?? 0,
    monthInspections: json['month_inspections'] as int? ?? 0,
    completionRate: (json['completion_rate'] as num?)?.toDouble() ?? 0.0,
    token: json['token'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'employee_id': employeeId,
    'name': name,
    'role': role,
    'region': region,
    'avatar_url': avatarUrl,
    'total_inspections': totalInspections,
    'month_inspections': monthInspections,
    'completion_rate': completionRate,
    'token': token,
  };
}

// ═══════════════════════════════════════════════════════
//  DEVICE MODEL
// ═══════════════════════════════════════════════════════
class DeviceModel {
  final String id;
  final String code;           // EGY-CAI-0452-PC
  final String name;           // Dell OptiPlex 7090
  final String type;           // computer / printer / camera / access_control
  final String brand;          // Dell, HP, Hikvision...
  final String location;       // مكتب 302 — مبنى أ
  final String building;       // مبنى الإدارة المركزية
  final String floor;
  final String room;
  final String status;         // good / maintenance / review / faulty
  final String? lastInspectorName;
  final DateTime? lastInspectionDate;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;

  const DeviceModel({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.brand,
    required this.location,
    required this.building,
    this.floor = '',
    this.room = '',
    required this.status,
    this.lastInspectorName,
    this.lastInspectionDate,
    this.latitude,
    this.longitude,
    this.imageUrl,
  });

  String get typeAr {
    switch (type) {
      case 'computer':       return 'حاسب آلي مكتبي';
      case 'laptop':         return 'حاسب آلي محمول';
      case 'printer':        return 'طابعة';
      case 'camera':         return 'كاميرا مراقبة';
      case 'access_control': return 'جهاز تحكم دخول';
      case 'projector':      return 'بروجيكتور';
      case 'scanner':        return 'ماسح ضوئي';
      default:               return 'جهاز آخر';
    }
  }

  String get statusAr {
    switch (status) {
      case 'good':        return 'سليم';
      case 'maintenance': return 'صيانة';
      case 'review':      return 'قيد المراجعة';
      case 'faulty':      return 'عطل';
      default:            return 'غير محدد';
    }
  }

  factory DeviceModel.fromJson(Map<String, dynamic> json) => DeviceModel(
    id: json['id'] as String,
    code: json['code'] as String,
    name: json['name'] as String,
    type: json['type'] as String,
    brand: json['brand'] as String? ?? '',
    location: json['location'] as String,
    building: json['building'] as String? ?? '',
    floor: json['floor'] as String? ?? '',
    room: json['room'] as String? ?? '',
    status: json['status'] as String,
    lastInspectorName: json['last_inspector_name'] as String?,
    lastInspectionDate: json['last_inspection_date'] != null
        ? DateTime.parse(json['last_inspection_date'] as String)
        : null,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    imageUrl: json['image_url'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'code': code, 'name': name, 'type': type, 'brand': brand,
    'location': location, 'building': building, 'floor': floor, 'room': room,
    'status': status, 'last_inspector_name': lastInspectorName,
    'last_inspection_date': lastInspectionDate?.toIso8601String(),
    'latitude': latitude, 'longitude': longitude, 'image_url': imageUrl,
  };
}

// ═══════════════════════════════════════════════════════
//  INSPECTION MODEL (Hive for offline)
// ═══════════════════════════════════════════════════════
@HiveType(typeId: 1)
class InspectionDraft extends HiveObject {
  @HiveField(0) String localId;
  @HiveField(1) String deviceId;
  @HiveField(2) String deviceCode;
  @HiveField(3) String result;       // good / minor / maintenance / faulty
  @HiveField(4) String notes;
  @HiveField(5) String? imagePath;
  @HiveField(6) double latitude;
  @HiveField(7) double longitude;
  @HiveField(8) DateTime createdAt;
  @HiveField(9) bool isSynced;
  @HiveField(10) String inspectorId;

  InspectionDraft({
    required this.localId,
    required this.deviceId,
    required this.deviceCode,
    required this.result,
    required this.notes,
    this.imagePath,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.isSynced = false,
    required this.inspectorId,
  });

  Map<String, dynamic> toApiJson() => {
    'device_id': deviceId,
    'result': result,
    'notes': notes,
    'latitude': latitude,
    'longitude': longitude,
    'inspected_at': createdAt.toIso8601String(),
  };
}

// ═══════════════════════════════════════════════════════
//  REPORT MODEL
// ═══════════════════════════════════════════════════════
class ReportModel {
  final String id;
  final String reportNumber;   // RPT-2025-08847
  final String deviceId;
  final String deviceName;
  final String deviceType;
  final String deviceCode;     // EGY-CAI-0452
  final String locationText;   // مبنى الإدارة المركزية — مكتب 302
  final String building;
  final String floor;
  final String result;
  final String notes;
  final String inspectorName;
  final String inspectorId;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final String? imageUrl;

  const ReportModel({
    required this.id,
    required this.reportNumber,
    required this.deviceId,
    required this.deviceName,
    required this.deviceType,
    this.deviceCode = '',
    this.locationText = '',
    this.building = '',
    this.floor = '',
    required this.result,
    required this.notes,
    required this.inspectorName,
    required this.inspectorId,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.imageUrl,
  });

  String get resultAr {
    switch (result) {
      case 'good':        return 'سليم';
      case 'minor':       return 'صيانة طفيفة';
      case 'maintenance': return 'صيانة';
      case 'faulty':      return 'عطل';
      default:            return result;
    }
  }

  factory ReportModel.fromJson(Map<String, dynamic> json) => ReportModel(
    id: json['id'] as String,
    reportNumber: json['report_number'] as String,
    deviceId: json['device_id'] as String,
    deviceName: json['device_name'] as String,
    deviceType: json['device_type'] as String,
    deviceCode: json['device_code'] as String? ?? '',
    locationText: json['location_text'] as String? ?? '',
    building: json['building'] as String? ?? '',
    floor: json['floor'] as String? ?? '',
    result: json['result'] as String,
    notes: json['notes'] as String? ?? '',
    inspectorName: json['inspector_name'] as String,
    inspectorId: json['inspector_id'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    createdAt: DateTime.parse(json['created_at'] as String),
    imageUrl: json['image_url'] as String?,
  );
}

// ═══════════════════════════════════════════════════════
//  HOME STATS MODEL
// ═══════════════════════════════════════════════════════
class TodayStats {
  final int totalInspected;
  final int good;
  final int needsMaintenance;
  final int underReview;

  const TodayStats({
    required this.totalInspected,
    required this.good,
    required this.needsMaintenance,
    required this.underReview,
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) => TodayStats(
    totalInspected: json['total'] as int,
    good: json['good'] as int,
    needsMaintenance: json['maintenance'] as int,
    underReview: json['review'] as int,
  );
}

// ═══════════════════════════════════════════════════════
//  SYNC STATUS MODEL
// ═══════════════════════════════════════════════════════
class SyncStatusModel {
  final bool isConnected;
  final int synced;
  final int pending;
  final int failed;
  final DateTime? lastSyncTime;
  final List<PendingSyncItem> pendingItems;

  const SyncStatusModel({
    required this.isConnected,
    required this.synced,
    required this.pending,
    required this.failed,
    this.lastSyncTime,
    this.pendingItems = const [],
  });
}

class PendingSyncItem {
  final String localId;
  final String deviceName;
  final String location;
  final double sizeMb;
  final DateTime queuedAt;
  final bool isFailed;

  const PendingSyncItem({
    required this.localId,
    required this.deviceName,
    required this.location,
    required this.sizeMb,
    required this.queuedAt,
    this.isFailed = false,
  });
}