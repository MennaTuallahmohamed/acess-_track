import 'package:access_track/core/api/api_config.dart';

// ═══════════════════════════════════════════════════════
//  API CONSTANTS
// ═══════════════════════════════════════════════════════
class ApiConstants {
  /// Prisma/Express backend (`ApiConfig`). Override with `--dart-define=API_BASE_URL=...`.
  static String get baseUrl => ApiConfig.baseUrl;
  static const connectTimeout = Duration(seconds: 30);
  static const receiveTimeout = Duration(seconds: 60);

  // Auth
  static const login          = '/auth/login';
  static const refreshToken   = '/auth/refresh';
  static const logout         = '/auth/logout';

  // Devices
  static const deviceByBarcode = '/devices/barcode';
  static const deviceById      = '/devices';

  // Inspections
  static const inspections     = '/inspections';
  static const submitInspection = '/inspections/submit';
  static const myInspections   = '/inspections/my';

  // Reports
  static const reports         = '/reports';
  static const reportById      = '/reports';

  // Sync
  static const syncPush        = '/sync/push';
  static const syncPull        = '/sync/pull';

  // Profile
  static const profile         = '/profile';
  static const monthlyStats    = '/profile/stats/monthly';
}

// ═══════════════════════════════════════════════════════
//  STORAGE KEYS
// ═══════════════════════════════════════════════════════
class StorageKeys {
  static const accessToken    = 'access_token';
  static const refreshToken   = 'refresh_token';
  static const userId         = 'user_id';
  static const userData       = 'user_data';
  static const rememberMe     = 'remember_me';
  static const savedUsername  = 'saved_username';
  static const lastSyncTime   = 'last_sync_time';
  static const pendingReports = 'pending_reports';
  static const deviceCache    = 'device_cache';
}

// ═══════════════════════════════════════════════════════
//  HIVE BOX NAMES
// ═══════════════════════════════════════════════════════
class HiveBoxes {
  static const pendingInspections = 'pending_inspections';
  static const cachedDevices      = 'cached_devices';
  static const cachedReports      = 'cached_reports';
  static const appSettings        = 'app_settings';
}

// ═══════════════════════════════════════════════════════
//  ENUMS
// ═══════════════════════════════════════════════════════
enum DeviceStatus { good, needsMaintenance, underReview, faulty }
enum DeviceType   { computer, printer, camera, accessControl, projector, scanner, other }
/// Aligned with Prisma `InspectionStatus`: OK, NOT_OK, PARTIAL, NOT_REACHABLE.
enum InspectionResult { ok, notOk, partial, notReachable }
enum SyncStatus   { synced, pending, failed }
enum UserRole     { technician, supervisor, admin, military }

// ═══════════════════════════════════════════════════════
//  DEVICE STATUS HELPERS
// ═══════════════════════════════════════════════════════
extension DeviceStatusExt on DeviceStatus {
  String get labelAr {
    switch (this) {
      case DeviceStatus.good:             return 'سليم';
      case DeviceStatus.needsMaintenance: return 'يحتاج صيانة';
      case DeviceStatus.underReview:      return 'قيد المراجعة';
      case DeviceStatus.faulty:           return 'عطل';
    }
  }
  String get apiValue {
    switch (this) {
      case DeviceStatus.good:             return 'good';
      case DeviceStatus.needsMaintenance: return 'maintenance';
      case DeviceStatus.underReview:      return 'review';
      case DeviceStatus.faulty:           return 'faulty';
    }
  }
}

extension DeviceTypeExt on DeviceType {
  String get labelAr {
    switch (this) {
      case DeviceType.computer:      return 'حاسب آلي';
      case DeviceType.printer:       return 'طابعة';
      case DeviceType.camera:        return 'كاميرا مراقبة';
      case DeviceType.accessControl: return 'جهاز تحكم دخول';
      case DeviceType.projector:     return 'بروجيكتور';
      case DeviceType.scanner:       return 'ماسح ضوئي';
      case DeviceType.other:         return 'أخرى';
    }
  }
  String get iconAsset {
    switch (this) {
      case DeviceType.computer:      return 'assets/icons/computer.svg';
      case DeviceType.printer:       return 'assets/icons/printer.svg';
      case DeviceType.camera:        return 'assets/icons/camera.svg';
      case DeviceType.accessControl: return 'assets/icons/access.svg';
      case DeviceType.projector:     return 'assets/icons/projector.svg';
      case DeviceType.scanner:       return 'assets/icons/scanner.svg';
      case DeviceType.other:         return 'assets/icons/device.svg';
    }
  }
}

extension InspectionResultExt on InspectionResult {
  String get labelAr {
    switch (this) {
      case InspectionResult.ok:
        return 'سليم';
      case InspectionResult.notOk:
        return 'غير سليم';
      case InspectionResult.partial:
        return 'جزئي';
      case InspectionResult.notReachable:
        return 'غير متاح للوصول';
    }
  }

  /// Draft / UI token (maps to Prisma via [mapDraftResultToInspectionStatus]).
  String get apiValue {
    switch (this) {
      case InspectionResult.ok:
        return 'ok';
      case InspectionResult.notOk:
        return 'notOk';
      case InspectionResult.partial:
        return 'partial';
      case InspectionResult.notReachable:
        return 'notReachable';
    }
  }
}

// ═══════════════════════════════════════════════════════
//  APP STRINGS (Arabic)
// ═══════════════════════════════════════════════════════
class AppStrings {
  // App
  static const appName       = 'نظام التفتيش الميداني';
  static const ministry      = 'وزارة التنمية المحلية';
  static const republic      = 'جمهورية مصر العربية';
  static const version       = 'الإصدار 3.0.0';

  // Auth
  static const employeeId    = 'الرقم الوظيفي';
  static const password      = 'كلمة المرور';
  static const login         = 'تسجيل الدخول';
  static const logout        = 'تسجيل الخروج';
  static const rememberMe    = 'تذكرني';
  static const forgotPass    = 'نسيت كلمة المرور؟';
  static const forAuth       = 'للمفتشين المعتمدين فقط';
  static const sslNote       = 'اتصال مشفر SSL/TLS';

  // Scan
  static const scanBarcode   = 'مسح الباركود';
  static const pointCamera   = 'وجّه الكاميرا نحو باركود الجهاز';
  static const orManual      = 'أو';
  static const manualInput   = 'إدخال رقم الجهاز يدوياً';
  static const searchDB      = 'بحث في قاعدة البيانات';
  static const devicePlaceholder = 'EGY-CAI-XXXX';

  // Device
  static const deviceDetails = 'تفاصيل الجهاز';
  static const deviceData    = 'بيانات الجهاز';
  static const deviceType    = 'النوع';
  static const location      = 'الموقع';
  static const maintenanceStatus = 'حالة الصيانة';
  static const lastInspection = 'آخر تفتيش';
  static const inspector     = 'المفتش';
  static const deviceLocation = 'موقع الجهاز';
  static const startInspection = 'بدء التفتيش الآن';

  // Inspection
  static const inspectionForm = 'نموذج التفتيش';
  static const deviceCondition = 'حالة الجهاز';
  static const notes         = 'الملاحظات';
  static const devicePhoto   = 'صورة الجهاز';
  static const locationTime  = 'الموقع والوقت — تسجيل تلقائي';
  static const sendReport    = 'إرسال تقرير التفتيش';

  // Success
  static const reportSent    = 'تم إرسال التقرير بنجاح!';
  static const reportSavedNote = 'تم حفظ تقرير التفتيش وتحديث حالة الجهاز في قاعدة البيانات الوزارية';
  static const reportSummary = 'ملخص التقرير';
  static const scanAnother   = 'مسح جهاز آخر';
  static const backHome      = 'العودة للرئيسية';

  // Reports
  static const reportsLog    = 'سجل التقارير';
  static const searchReports = 'بحث في التقارير...';

  // Profile
  static const myProfile     = 'حسابي';
  static const personalData  = 'بياناتي الشخصية';
  static const notifications = 'إعدادات الإشعارات';
  static const security      = 'الأمان وكلمة المرور';
  static const monthlyReports = 'تقاريري الشهرية';
  static const totalInspections = 'إجمالي الفحوصات';
  static const thisMonth     = 'هذا الشهر';
  static const completionRate = 'معدل الإنجاز';

  // Sync
  static const syncTitle     = 'المزامنة مع الخادم';
  static const connected     = 'متصل بالخادم الوزاري';
  static const syncNow       = 'مزامنة الآن';
  static const offlineMode   = 'وضع عدم الاتصال';
  static const offlineNote   = 'يمكنك متابعة التفتيش بدون إنترنت، سيتم رفع التقارير تلقائياً عند الاتصال بالشبكة';

  // Navigation
  static const navHome       = 'الرئيسية';
  static const navReports    = 'التقارير';
  static const navSync       = 'مزامنة';
  static const navProfile    = 'حسابي';

  // Common
  static const today         = 'اليوم';
  static const yesterday     = 'أمس';
  static const reportNumber  = 'رقم التقرير';
  static const device        = 'الجهاز';
  static const status        = 'الحالة';
  static const coordinates   = 'الإحداثيات';
  static const loading       = 'جاري التحميل...';
  static const error         = 'حدث خطأ';
  static const retry         = 'إعادة المحاولة';
  static const cancel        = 'إلغاء';
  static const confirm       = 'تأكيد';
  static const save          = 'حفظ';
}