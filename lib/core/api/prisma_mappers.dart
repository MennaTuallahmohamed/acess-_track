import 'package:access_track/core/modals/models.dart';

String mapDeviceStatusFromPrisma(String? s) {
  switch (s) {
    case 'OK':
      return 'good';
    case 'NEEDS_MAINTENANCE':
    case 'UNDER_MAINTENANCE':
      return 'maintenance';
    case 'OUT_OF_SERVICE':
      return 'faulty';
    default:
      return 'good';
  }
}

String mapDeviceTypeSlug(Map<String, dynamic>? deviceType) {
  final name = (deviceType?['name'] as String?)?.toLowerCase() ?? '';
  if (name.contains('print') || name.contains('طابعة')) return 'printer';
  if (name.contains('scan') || name.contains('ماسح')) return 'scanner';
  if (name.contains('cam') || name.contains('كام')) return 'camera';
  if (name.contains('access') || name.contains('دخول')) return 'access_control';
  if (name.contains('project') || name.contains('بروج')) return 'projector';
  if (name.contains('laptop') || name.contains('محمول')) return 'laptop';
  if (name.contains('computer') ||
      name.contains('حاسب') ||
      name.contains('pc')) {
    return 'computer';
  }
  return 'computer';
}

DeviceModel deviceModelFromPrisma(Map<String, dynamic> json) {
  final loc = json['location'] as Map<String, dynamic>?;
  final dt = json['deviceType'] as Map<String, dynamic>?;
  final building = loc?['building'] as String? ?? '';
  final zone = loc?['zone'] as String? ?? '';
  final lane = loc?['lane'] as String? ?? '';
  final cluster = loc?['cluster'] as String? ?? '';
  final locationText = [
    if (cluster.isNotEmpty) cluster,
    if (building.isNotEmpty) building,
    if (zone.isNotEmpty) zone,
  ].join(' — ');
  final lastAt = json['lastInspectionAt'] ?? json['lastInspectionRecordAt'];
  DateTime? last;
  if (lastAt is String) last = DateTime.tryParse(lastAt);

  return DeviceModel(
    id: '${json['id']}',
    code: json['deviceCode'] as String? ?? json['barcode'] as String? ?? '',
    name: json['deviceName'] as String? ?? '',
    type: mapDeviceTypeSlug(dt),
    brand: (json['manufacturer'] as String?)?.trim().isNotEmpty == true
        ? json['manufacturer'] as String
        : (json['modelNumber'] as String? ?? ''),
    location: locationText.isNotEmpty ? locationText : (building.isNotEmpty ? building : '—'),
    building: building,
    floor: zone.isNotEmpty ? zone : lane,
    room: lane,
    status: mapDeviceStatusFromPrisma(json['currentStatus'] as String?),
    lastInspectorName: json['lastInspectorName'] as String?,
    lastInspectionDate: last,
    latitude: null,
    longitude: null,
    imageUrl: null,
  );
}

/// Maps Prisma `InspectionStatus` to UI slug for badges/lists.
String mapInspectionApiStatusToUi(String? s) {
  switch (s) {
    case 'OK':
      return 'good';
    case 'PARTIAL':
      return 'minor';
    case 'NOT_OK':
      return 'faulty';
    case 'NOT_REACHABLE':
      return 'review';
    default:
      return 'good';
  }
}

/// Maps [InspectionDraft.result] / [InspectionResult.apiValue] to Prisma enum.
String mapDraftResultToInspectionStatus(String result) {
  switch (result) {
    case 'ok':
    case 'good':
      return 'OK';
    case 'notOk':
    case 'faulty':
    case 'maintenance':
      return 'NOT_OK';
    case 'partial':
    case 'minor':
      return 'PARTIAL';
    case 'notReachable':
      return 'NOT_REACHABLE';
    default:
      return 'OK';
  }
}

ReportModel reportModelFromPrismaInspection(Map<String, dynamic> json) {
  final device = json['device'] as Map<String, dynamic>?;
  final tech = json['technician'] as Map<String, dynamic>?;
  final dt = device?['deviceType'] as Map<String, dynamic>?;
  final loc = device?['location'] as Map<String, dynamic>?;
  final inspectedAt = json['inspectedAt'];
  var created = DateTime.now();
  if (inspectedAt is String) {
    created = DateTime.tryParse(inspectedAt) ?? created;
  }

  final techName = () {
    final fn = tech?['fullName'] as String?;
    if (fn != null && fn.trim().isNotEmpty) return fn.trim();
    final parts = [tech?['firstName'], tech?['lastName']]
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '—';
    return parts.join(' ');
  }();

  final locText = json['locationText'] as String?;
  final fallbackLoc = [
    if (loc?['building'] != null) loc!['building'] as String,
    if (loc?['zone'] != null) loc!['zone'] as String,
  ].where((s) => s.isNotEmpty).join(' — ');

  return ReportModel(
    id: '${json['id']}',
    reportNumber: 'INS-${json['id']}',
    deviceId: '${json['deviceId']}',
    deviceName: device?['deviceName'] as String? ?? '',
    deviceType: mapDeviceTypeSlug(dt),
    deviceCode: device?['deviceCode'] as String? ??
        device?['barcode'] as String? ??
        '',
    locationText: (locText != null && locText.isNotEmpty) ? locText : fallbackLoc,
    building: loc?['building'] as String? ?? '',
    floor: loc?['zone'] as String? ?? '',
    result: mapInspectionApiStatusToUi(json['inspectionStatus'] as String?),
    notes: json['notes'] as String? ?? '',
    inspectorName: techName,
    inspectorId: '${json['technicianId']}',
    latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
    longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
    createdAt: created,
    imageUrl: null,
  );
}

ReportModel reportModelFromMyHistory(Map<String, dynamic> json) {
  final inspectedAt = json['inspectedAt'];
  var created = DateTime.now();
  if (inspectedAt is String) {
    created = DateTime.tryParse(inspectedAt) ?? created;
  }
  return ReportModel(
    id: '${json['inspectionId']}',
    reportNumber: json['reportNumber'] as String? ?? 'RPT-${json['inspectionId']}',
    deviceId: '${json['deviceId']}',
    deviceName: json['deviceName'] as String? ?? '',
    deviceType: 'computer',
    deviceCode: '',
    locationText: json['locationText'] as String? ?? '',
    building: '',
    floor: '',
    result: mapInspectionApiStatusToUi(json['inspectionStatus'] as String?),
    notes: '',
    inspectorName: '',
    inspectorId: '',
    latitude: 0,
    longitude: 0,
    createdAt: created,
    imageUrl: null,
  );
}

TodayStats todayStatsFromDashboard(Map<String, dynamic> d) {
  return TodayStats(
    totalInspected: (d['todayInspections'] as num?)?.toInt() ?? 0,
    good: (d['okDevices'] as num?)?.toInt() ?? 0,
    needsMaintenance: (d['needMaintenance'] as num?)?.toInt() ?? 0,
    underReview: (d['pendingReview'] as num?)?.toInt() ?? 0,
  );
}
