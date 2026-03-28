import 'package:access_track/app_localizations.dart';
import 'package:access_track/auth_screens.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:access_track/core/modals/models.dart';
import 'package:access_track/home_screen.dart';
import 'package:access_track/inspection_screens.dart';
import 'package:access_track/monthly_reports_screen.dart';
import 'package:access_track/notifications_screen.dart';
import 'package:access_track/profile_pages.dart';
import 'package:access_track/remaining_screens.dart';
import 'package:access_track/scan_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/widgets/widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(LanguageController(child: const _AppRoot()));
}

class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    final langCtrl = LanguageController.of(context);
    final isAr = langCtrl.locale.languageCode == 'ar';

    return MaterialApp(
      title: 'Field Inspection System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      navigatorKey: navigatorKey,
      locale: langCtrl.locale,
      supportedLocales: const [Locale('ar', 'EG'), Locale('en', 'US')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (ctx, child) => Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: const AppShell(),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  APP SHELL
// ═══════════════════════════════════════════════════════
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _splashDone = false;
  bool _loggedIn   = false;
  int  _navIndex   = 0;
  UserModel? _user;

  late final TodayStats        _stats;
  late final List<ReportModel> _reports;
  late final SyncStatusModel   _syncStatus;

  @override
  void initState() {
    super.initState();
    _stats  = const TodayStats(totalInspected: 24, good: 19, needsMaintenance: 3, underReview: 2);
    _reports = _mockReports();
    _syncStatus = SyncStatusModel(
      isConnected: true, synced: 24, pending: 2, failed: 0,
      lastSyncTime: DateTime.now().subtract(const Duration(minutes: 13)),
      pendingItems: [
        PendingSyncItem(
          localId: '1', deviceName: 'مبنى-ب — طابعة HP', location: 'قسم الأرشيف',
          sizeMb: 1.2, queuedAt: DateTime.now().subtract(const Duration(minutes: 8)),
        ),
      ],
    );
  }

  List<ReportModel> _mockReports() => [
    ReportModel(id: '1', reportNumber: 'RPT-08847', deviceId: 'd1',
      deviceName: 'حاسب آلي Dell OptiPlex 7090', deviceType: 'computer',
      deviceCode: 'EGY-CAI-0452-PC',
      locationText: 'مبنى الإدارة المركزية — مكتب 302',
      building: 'مبنى الإدارة المركزية', floor: 'الطابق الثالث',
      result: 'good', notes: 'يعمل بكفاءة تامة، تم فحص جميع المكونات الداخلية والخارجية',
      inspectorName: 'م. أحمد حسين', inspectorId: 'u1',
      latitude: 30.0444, longitude: 31.2357,
      createdAt: DateTime.now().subtract(const Duration(minutes: 33)),
    ),
    ReportModel(id: '2', reportNumber: 'RPT-08843', deviceId: 'd2',
      deviceName: 'طابعة HP LaserJet Pro M404n', deviceType: 'printer',
      deviceCode: 'EGY-CAI-0321-PRN',
      locationText: 'مبنى ب — قسم الأرشيف، مكتب 105',
      building: 'مبنى ب', floor: 'الطابق الأول',
      result: 'faulty', notes: 'لا تعمل — تحتاج تغيير كارتريدج وصيانة دورية شاملة',
      inspectorName: 'م. أحمد حسين', inspectorId: 'u1',
      latitude: 30.0448, longitude: 31.2361,
      createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 38)),
    ),
    ReportModel(id: '3', reportNumber: 'RPT-08839', deviceId: 'd3',
      deviceName: 'كاميرا مراقبة Hikvision DS-2CD #7', deviceType: 'camera',
      deviceCode: 'EGY-CAI-0189-CAM',
      locationText: 'المدخل الرئيسي — بوابة الدخول الشمالية',
      building: 'المبنى الرئيسي', floor: 'الطابق الأرضي',
      result: 'maintenance', notes: 'الزاوية بحاجة معايرة، الصورة غير واضحة ليلاً بسبب الإضاءة',
      inspectorName: 'م. خالد رضا', inspectorId: 'u2',
      latitude: 30.0441, longitude: 31.2349,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2, minutes: 50)),
    ),
    ReportModel(id: '4', reportNumber: 'RPT-08831', deviceId: 'd4',
      deviceName: 'شاشة Samsung 24" Business S24R650', deviceType: 'computer',
      deviceCode: 'EGY-CAI-0577-MON',
      locationText: 'قاعة الاجتماعات — الطابق الثاني',
      building: 'مبنى الإدارة المركزية', floor: 'الطابق الثاني',
      result: 'good', notes: 'الشاشة تعمل بكفاءة — تم ضبط درجة السطوع',
      inspectorName: 'م. أحمد حسين', inspectorId: 'u1',
      latitude: 30.0444, longitude: 31.2357,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 4, minutes: 30)),
    ),
    ReportModel(id: '5', reportNumber: 'RPT-08822', deviceId: 'd5',
      deviceName: 'جهاز تحكم دخول Hikvision DS-K1T341', deviceType: 'access_control',
      deviceCode: 'EGY-CAI-0088-ACC',
      locationText: 'بوابة 7 — مدخل الجناح الغربي',
      building: 'الجناح الغربي', floor: 'الطابق الأرضي',
      result: 'minor', notes: 'بطارية احتياطية تحتاج استبدال خلال الشهر القادم',
      inspectorName: 'م. أحمد حسين', inspectorId: 'u1',
      latitude: 30.0439, longitude: 31.2344,
      createdAt: DateTime.now().subtract(const Duration(days: 3, hours: 1)),
    ),
    ReportModel(id: '6', reportNumber: 'RPT-08815', deviceId: 'd6',
      deviceName: 'بروجيكتور Epson EB-X51 XGA', deviceType: 'projector',
      deviceCode: 'EGY-CAI-0201-PRJ',
      locationText: 'قاعة التدريب الكبرى — الطابق الثالث',
      building: 'مبنى التدريب', floor: 'الطابق الثالث',
      result: 'good', notes: 'يعمل بشكل ممتاز، الفلتر نظيف وتمت المعايرة',
      inspectorName: 'م. خالد رضا', inspectorId: 'u2',
      latitude: 30.0451, longitude: 31.2368,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    ReportModel(id: '7', reportNumber: 'RPT-08801', deviceId: 'd7',
      deviceName: 'ماسح ضوئي Canon imageFORMULA R40', deviceType: 'printer',
      deviceCode: 'EGY-CAI-0412-SCN',
      locationText: 'مكتب السكرتارية — الطابق الأول',
      building: 'مبنى الإدارة المركزية', floor: 'الطابق الأول',
      result: 'faulty', notes: 'توقف عن العمل تماماً — يحتاج فحص من الشركة المورّدة مباشرة',
      inspectorName: 'م. أحمد حسين', inspectorId: 'u1',
      latitude: 30.0444, longitude: 31.2357,
      createdAt: DateTime.now().subtract(const Duration(days: 7, hours: 3)),
    ),
  ];

  Future<bool> _handleLogin(String empId, String password) async {
    await Future.delayed(const Duration(milliseconds: 1400));
    setState(() {
      _user = UserModel(
        id: 'u1', employeeId: empId,
        name: 'أحمد حسين إبراهيم', role: 'supervisor', region: 'القاهرة',
        totalInspections: 284, monthInspections: 24, completionRate: 97,
        token: 'demo_token',
      );
      _loggedIn = true;
    });
    return true;
  }

  DeviceModel _mockDevice(String code) => DeviceModel(
    id: 'd_${code.hashCode}', code: code, name: 'Dell OptiPlex 7090',
    type: 'computer', brand: 'Dell OptiPlex', location: 'مكتب 302',
    building: 'مبنى الإدارة المركزية', floor: 'الطابق الثالث', room: 'مكتب 302',
    status: 'good', lastInspectorName: 'م. خالد رضا',
    lastInspectionDate: DateTime(2025, 3, 12),
    latitude: 30.04, longitude: 31.23,
  );

  Future<String?> _handleSubmit(InspectionDraft draft) async {
    await Future.delayed(const Duration(milliseconds: 1800));
    return null;
  }

  void _openScan() => Navigator.push(context, MaterialPageRoute(
    builder: (_) => ScanBarcodeScreen(
      onBarcodeScanned: (c) { Navigator.pop(context); _openDevice(c); },
      onManualSearch:   (c) { Navigator.pop(context); _openDevice(c); },
      recentScans: const ['EGY-CAI-0452'],
    ),
  ));

  void _openDevice(String code) {
    final device = _mockDevice(code);
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => DeviceDetailsScreen(
        device: device,
        onBack: () => Navigator.pop(context),
        onStartInspection: () {
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (_) => InspectionFormScreen(
              device: device,
              onBack: () => Navigator.pop(context),
              onSubmit: (draft) async {
                final err = await _handleSubmit(draft);
                if (err == null && mounted) {
                  Navigator.pushReplacement(context, MaterialPageRoute(
                    builder: (_) => InspectionSuccessScreen(
                      reportNumber: 'RPT-2025-${DateTime.now().millisecond + 8000}',
                      deviceName: device.name, result: draft.result,
                      inspectorName: _user!.name,
                      lat: draft.latitude, lng: draft.longitude,
                      onScanAnother: () => Navigator.of(context).popUntil((r) => r.isFirst),
                      onGoHome: () {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        setState(() => _navIndex = 0);
                      },
                    ),
                  ));
                }
                return err;
              },
            ),
          ));
        },
      ),
    ));
  }

  void _openPersonalData() => Navigator.push(context, MaterialPageRoute(
    builder: (_) => PersonalDataScreen(user: _user!),
  ));

  void _openSettings() => Navigator.push(context, MaterialPageRoute(
    builder: (_) => const SettingsScreen(),
  ));

  void _openMonthlyReports() => Navigator.push(context, MaterialPageRoute(
    builder: (_) => MonthlyReportsScreen(
      reports: _reports,
      inspectorName: _user!.name,
      region: _user!.region,
    ),
  ));

  void _openNotifications() => Navigator.push(context, MaterialPageRoute(
    builder: (_) => const NotificationsScreen(),
  ));

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) return SplashScreen(onFinished: () => setState(() => _splashDone = true));
    if (!_loggedIn)   return LoginScreen(onLogin: _handleLogin);

    return _MainShell(
      user: _user!,
      navIndex: _navIndex,
      stats: _stats,
      reports: _reports,
      syncStatus: _syncStatus,
      onNavChange: (i) => i == 2 ? _openScan() : setState(() => _navIndex = i),
      onScan: _openScan,
      onReportTap: (_) {},
      onNotifications: _openNotifications,
      onMonthlyReports: _openMonthlyReports,
      onPersonalData: _openPersonalData,
      onSettings: _openSettings,
      onLogout: () => setState(() { _loggedIn = false; _navIndex = 0; }),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  MAIN SHELL
// ═══════════════════════════════════════════════════════
class _MainShell extends StatelessWidget {
  final UserModel user;
  final int navIndex;
  final TodayStats stats;
  final List<ReportModel> reports;
  final SyncStatusModel syncStatus;
  final Function(int) onNavChange;
  final VoidCallback onScan, onNotifications, onMonthlyReports, onPersonalData, onSettings, onLogout;
  final Function(ReportModel) onReportTap;

  const _MainShell({
    required this.user, required this.navIndex, required this.stats,
    required this.reports, required this.syncStatus, required this.onNavChange,
    required this.onScan, required this.onReportTap, required this.onNotifications,
    required this.onMonthlyReports, required this.onPersonalData,
    required this.onSettings, required this.onLogout,
  });

  Widget _screen(AppLocalizations l) {
    switch (navIndex) {
      case 0: return HomeScreen(
        user: user, stats: stats, recentReports: reports.take(3).toList(),
        onScan: onScan, onReportTap: onReportTap,
        onSeeAllReports: () => onNavChange(1),
        onNotifications: onNotifications,
      );
      case 1: return ReportsScreen(reports: reports, onReportTap: onReportTap);
      case 3: return SyncScreen(status: syncStatus, onSync: () {});
      case 4: return ProfileScreen(
        user: user, onLogout: onLogout,
        onPersonalData: onPersonalData, onNotifications: onNotifications,
        onSecurity: onSettings, onMonthlyReports: onMonthlyReports,
      );
      default: return HomeScreen(
        user: user, stats: stats, recentReports: reports.take(3).toList(),
        onScan: onScan, onReportTap: onReportTap,
        onSeeAllReports: () => onNavChange(1),
        onNotifications: onNotifications,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: _screen(l),
      bottomNavigationBar: AppBottomNav(
        currentIndex: navIndex == 2 ? 0 : navIndex,
        onTap: onNavChange,
        l: l,
      ),
    );
  }
}