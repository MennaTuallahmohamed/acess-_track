import 'package:access_track/app_localizations.dart';
import 'package:access_track/auth_screens.dart';
import 'package:access_track/core/api/access_track_api.dart';
import 'package:access_track/core/api/dio_client.dart';
import 'package:access_track/core/api/prisma_mappers.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:access_track/core/modals/models.dart';
import 'package:access_track/core/widgets/widgets.dart';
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

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const _RootApp());
}

// ── Root: owns LanguageController state ─────────────────
class _RootApp extends StatefulWidget {
  const _RootApp();
  @override
  State<_RootApp> createState() => _RootAppState();
}

class _RootAppState extends State<_RootApp> {
  Locale _locale = const Locale('ar', 'EG');

  void setLocale(Locale l) => setState(() => _locale = l);

  @override
  Widget build(BuildContext context) {
    final isAr = _locale.languageCode == 'ar';
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    return _LocaleScope(
      locale: _locale,
      onSetLocale: setLocale,
      child: MaterialApp(
        title: 'Field Inspection System',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: navigatorKey,
        locale: _locale,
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
        home: _AppShell(onSetLocale: setLocale, currentLocale: _locale),
      ),
    );
  }
}

// ── Locale scope (makes setLocale accessible down the tree) ─
class _LocaleScope extends InheritedWidget {
  final Locale locale;
  final void Function(Locale) onSetLocale;
  const _LocaleScope(
      {required this.locale, required this.onSetLocale, required super.child});

  static _LocaleScope of(BuildContext ctx) =>
      ctx.dependOnInheritedWidgetOfExactType<_LocaleScope>()!;

  @override
  bool updateShouldNotify(_LocaleScope old) => locale != old.locale;
}

// Helper used by Profile / Settings to change language
void changeAppLocale(BuildContext context, Locale locale) {
  _LocaleScope.of(context).onSetLocale(locale);
}

// ── Language Controller shim (used in Profile/Settings) ──
// Keep old API working
class LanguageController extends StatelessWidget {
  final Widget child;
  const LanguageController({super.key, required this.child});
  @override
  Widget build(BuildContext context) => child;
  // Not needed anymore — use changeAppLocale
}

class LanguageControllerState {
  final BuildContext _ctx;
  LanguageControllerState(this._ctx);
  Locale get locale => _LocaleScope.of(_ctx).locale;
  void setLocale(Locale l) => changeAppLocale(_ctx, l);
  static LanguageControllerState of(BuildContext ctx) =>
      LanguageControllerState(ctx);
}

// ══════════════════════════════════════════════════════════
//  APP SHELL
// ══════════════════════════════════════════════════════════
class _AppShell extends StatefulWidget {
  final void Function(Locale) onSetLocale;
  final Locale currentLocale;
  const _AppShell({required this.onSetLocale, required this.currentLocale});
  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  bool _splashDone = false;
  bool _loggedIn = false;
  int _navIndex = 0;
  UserModel? _user;

  late final AccessTrackApi _api;
  List<ReportModel> _reports = [];
  TodayStats _stats = const TodayStats(
    totalInspected: 0,
    good: 0,
    needsMaintenance: 0,
    underReview: 0,
  );
  SyncStatusModel _syncStatus = SyncStatusModel(
    isConnected: false,
    synced: 0,
    pending: 0,
    failed: 0,
    lastSyncTime: null,
    pendingItems: const [],
  );

  @override
  void initState() {
    super.initState();
    _api = AccessTrackApi(createAccessTrackDio());
  }

  Future<void> _refreshDashboard() async {
    try {
      await _api.pingHealth();
      final dash = await _api.fetchTechnicianDashboard();
      final raw = await _api.fetchMyHistory();
      final reports = <ReportModel>[];
      for (final e in raw) {
        if (e is Map<String, dynamic>) {
          reports.add(reportModelFromMyHistory(e));
        } else if (e is Map) {
          reports.add(reportModelFromMyHistory(Map<String, dynamic>.from(e)));
        }
      }
      if (!mounted) return;
      setState(() {
        _stats = todayStatsFromDashboard(Map<String, dynamic>.from(dash));
        _reports = reports;
        _syncStatus = SyncStatusModel(
          isConnected: true,
          synced: reports.length,
          pending: 0,
          failed: 0,
          lastSyncTime: DateTime.now(),
          pendingItems: const [],
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _syncStatus = SyncStatusModel(
          isConnected: false,
          synced: _reports.length,
          pending: 0,
          failed: 0,
          lastSyncTime: _syncStatus.lastSyncTime,
          pendingItems: const [],
        );
      });
    }
  }

  Future<void> _performLogout() async {
    await _api.logout();
    if (!mounted) return;
    setState(() {
      _loggedIn = false;
      _navIndex = 0;
      _user = null;
      _reports = [];
      _stats = const TodayStats(
        totalInspected: 0,
        good: 0,
        needsMaintenance: 0,
        underReview: 0,
      );
    });
  }

  Future<bool> _handleLogin(String empId, String pass) async {
    try {
      final data = await _api.login(emailOrUsername: empId, password: pass);
      if (data['accessToken'] == null) return false;
      var user = UserModel.fromLoginEnvelope(data);
      try {
        final me = await _api.fetchMe();
        user = user.copyWithProfile(me);
      } catch (_) {}
      setState(() {
        _user = user;
        _loggedIn = true;
      });
      await _refreshDashboard();
      return true;
    } catch (_) {
      return false;
    }
  }

  void _openScan() => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ScanBarcodeScreen(
            onBarcodeScanned: (c) {
              Navigator.pop(context);
              _openDevice(c);
            },
            onManualSearch: (c) {
              Navigator.pop(context);
              _openDevice(c);
            },
            recentScans: _reports
                .take(8)
                .map((r) => r.deviceCode)
                .where((c) => c.isNotEmpty)
                .toList(),
          ),
        ),
      );

  Future<void> _openDevice(String code) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final json = await _api.lookupDevice(code);
      final device = deviceModelFromPrisma(json);
      if (!mounted) return;
      Navigator.of(context).pop();
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => DeviceDetailsScreen(
            device: device,
            onBack: () => Navigator.pop(context),
            onStartInspection: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => InspectionFormScreen(
                    device: device,
                    technicianId: _user!.apiUserId,
                    onBack: () => Navigator.pop(context),
                    onSubmit: (draft) async {
                      final tid = _user!.apiUserId;
                      if (tid == null) {
                        return 'حساب المستخدم غير مرتبط بالخادم';
                      }
                      final pid = int.tryParse(draft.deviceId);
                      if (pid == null) {
                        return 'معرف الجهاز غير صالح';
                      }
                      try {
                        final locationText = [
                          if (device.building.isNotEmpty) device.building,
                          if (device.location.isNotEmpty) device.location,
                        ].join(' — ');
                        final res = await _api.createInspection(
                          deviceId: pid,
                          technicianId: tid,
                          inspectionStatus:
                              mapDraftResultToInspectionStatus(draft.result),
                          issueReason: draft.issueReason.isNotEmpty
                              ? draft.issueReason
                              : null,
                          notes:
                              draft.notes.isNotEmpty ? draft.notes : null,
                          latitude: draft.latitude,
                          longitude: draft.longitude,
                          locationText: locationText.isNotEmpty
                              ? locationText
                              : null,
                          inspectedAt: draft.createdAt,
                        );
                        final inspectionId = res['id'] as int?;
                        final reportNumber = res['reportNumber'] as String? ??
                            'INS-${inspectionId ?? ''}';
                        if (inspectionId != null &&
                            draft.imagePath != null &&
                            draft.imagePath!.isNotEmpty) {
                          await _api.uploadInspectionImage(
                            inspectionId: inspectionId,
                            filePath: draft.imagePath!,
                          );
                        }
                        await _refreshDashboard();
                        if (!mounted) return null;
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InspectionSuccessScreen(
                              reportNumber: reportNumber,
                              deviceName: device.name,
                              result: draft.result,
                              inspectorName: _user!.name,
                              lat: draft.latitude,
                              lng: draft.longitude,
                              onScanAnother: () => Navigator.of(context)
                                  .popUntil((r) => r.isFirst),
                              onGoHome: () {
                                Navigator.of(context)
                                    .popUntil((r) => r.isFirst);
                                setState(() => _navIndex = 0);
                              },
                            ),
                          ),
                        );
                        return null;
                      } catch (e) {
                        return 'فشل الإرسال: $e';
                      }
                    },
                  ),
                ),
              );
            },
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'لم يتم العثور على الجهاز أو تعذر الاتصال بالخادم',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        );
      }
    }
  }

  void _openMonthlyReports() => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => MonthlyReportsScreen(
              reports: _reports,
              inspectorName: _user!.name,
              region: _user!.region)));
  void _openNotifications() => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NotificationsScreen(api: _api),
        ),
      );

  Future<void> _openPersonalData() async {
    try {
      final me = await _api.fetchMe();
      if (!mounted) return;
      setState(() => _user = _user!.copyWithProfile(me));
    } catch (_) {}
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PersonalDataScreen(user: _user!),
      ),
    );
  }
  void _openSettings() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const SettingsScreen()));

  // Show stat details bottom sheet
  void _openStatDetails(BuildContext ctx, String type) {
    final l = AppLocalizations.of(ctx);
    final List<ReportModel> filtered;
    final String title;
    switch (type) {
      case 'total':
        filtered = _reports.where((r) => _isToday(r.createdAt)).toList();
        title = l.statTotalInspected;
        break;
      case 'good':
        filtered = _reports.where((r) => r.result == 'good').toList();
        title = l.statGood;
        break;
      case 'maintenance':
        filtered = _reports
            .where((r) => r.result == 'minor' || r.result == 'faulty')
            .toList();
        title = l.statNeedsMaint;
        break;
      case 'review':
        filtered = _reports.where((r) => r.result == 'review').toList();
        title = l.statUnderReview;
        break;
      default:
        filtered = _reports;
        title = l.reportsLog;
    }
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StatDetailSheet(reports: filtered, title: title, l: l),
    );
  }

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.day == n.day && d.month == n.month && d.year == n.year;
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashDone)
      return SplashScreen(onFinished: () => setState(() => _splashDone = true));
    if (!_loggedIn) return LoginScreen(onLogin: _handleLogin);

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
      onStatTap: (type) => _openStatDetails(context, type),
      onLogout: () {
        _performLogout();
      },
      onSetLocale: widget.onSetLocale,
      currentLocale: widget.currentLocale,
    );
  }
}

// ══════════════════════════════════════════════════════════
//  STAT DETAIL BOTTOM SHEET
// ══════════════════════════════════════════════════════════
class _StatDetailSheet extends StatelessWidget {
  final List<ReportModel> reports;
  final String title;
  final AppLocalizations l;
  const _StatDetailSheet(
      {required this.reports, required this.title, required this.l});

  String _fmtTime(DateTime d) {
    final hm =
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    final ap = d.hour < 12 ? (l.isAr ? 'ص' : 'AM') : (l.isAr ? 'م' : 'PM');
    return '$hm $ap';
  }

  IconData _icon(String t) {
    switch (t) {
      case 'computer':
      case 'laptop':
        return Icons.computer_rounded;
      case 'printer':
        return Icons.print_rounded;
      case 'camera':
        return Icons.videocam_rounded;
      case 'access_control':
        return Icons.sensor_door_rounded;
      case 'projector':
        return Icons.cast_rounded;
      default:
        return Icons.devices_other_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceGrey,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2))),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(children: [
                Expanded(child: Text(title, style: AppText.h3)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('${reports.length}',
                      style:
                          AppText.bodyMed.copyWith(color: AppColors.primary)),
                ),
              ]),
            ),
            const Divider(height: 1, color: AppColors.border),
            // List
            Expanded(
              child: reports.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.inbox_rounded,
                          size: 48, color: AppColors.textHint),
                      const SizedBox(height: 12),
                      Text(l.noResults,
                          style: AppText.body
                              .copyWith(color: AppColors.textSecondary)),
                    ]))
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(16),
                      itemCount: reports.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final r = reports[i];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border)),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: _statusColor(r.result)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(_icon(r.deviceType),
                                        color: _statusColor(r.result),
                                        size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text(r.deviceName,
                                            style: AppText.bodyMed,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 2),
                                        Text(
                                            r.deviceCode.isNotEmpty
                                                ? r.deviceCode
                                                : r.reportNumber,
                                            style: const TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 11,
                                                color: AppColors.accent,
                                                fontWeight: FontWeight.w600)),
                                      ])),
                                  StatusBadge(
                                      label: l.statusLabel(r.result),
                                      type: statusFromString(r.result),
                                      isSmall: true),
                                ]),
                                if (r.locationText.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Row(children: [
                                    const Icon(Icons.location_on_rounded,
                                        size: 13, color: AppColors.textHint),
                                    const SizedBox(width: 4),
                                    Expanded(
                                        child: Text(r.locationText,
                                            style: AppText.caption,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis)),
                                  ]),
                                ],
                                const SizedBox(height: 6),
                                Row(children: [
                                  const Icon(Icons.access_time_rounded,
                                      size: 13, color: AppColors.textHint),
                                  const SizedBox(width: 4),
                                  Text(_fmtTime(r.createdAt),
                                      style: AppText.caption),
                                  const Spacer(),
                                  const Icon(Icons.person_outline_rounded,
                                      size: 13, color: AppColors.textHint),
                                  const SizedBox(width: 4),
                                  Text(r.inspectorName, style: AppText.caption),
                                ]),
                                if (r.notes.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color: AppColors.surfaceGrey,
                                        borderRadius: BorderRadius.circular(8)),
                                    child: Text(r.notes,
                                        style:
                                            AppText.small.copyWith(height: 1.5),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                              ]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'good':
        return AppColors.success;
      case 'faulty':
        return AppColors.error;
      case 'maintenance':
        return AppColors.warning;
      case 'minor':
        return AppColors.maintenance;
      case 'review':
        return AppColors.info;
      default:
        return AppColors.info;
    }
  }
}

// ══════════════════════════════════════════════════════════
//  MAIN SHELL
// ══════════════════════════════════════════════════════════
class _MainShell extends StatelessWidget {
  final UserModel user;
  final int navIndex;
  final TodayStats stats;
  final List<ReportModel> reports;
  final SyncStatusModel syncStatus;
  final Function(int) onNavChange;
  final VoidCallback onScan,
      onNotifications,
      onMonthlyReports,
      onPersonalData,
      onSettings,
      onLogout;
  final Function(ReportModel) onReportTap;
  final Function(String) onStatTap;
  final void Function(Locale) onSetLocale;
  final Locale currentLocale;

  const _MainShell({
    required this.user,
    required this.navIndex,
    required this.stats,
    required this.reports,
    required this.syncStatus,
    required this.onNavChange,
    required this.onScan,
    required this.onReportTap,
    required this.onNotifications,
    required this.onMonthlyReports,
    required this.onPersonalData,
    required this.onSettings,
    required this.onLogout,
    required this.onStatTap,
    required this.onSetLocale,
    required this.currentLocale,
  });

  Widget _screen(AppLocalizations l) {
    switch (navIndex) {
      case 0:
        return HomeScreen(
            user: user,
            stats: stats,
            recentReports: reports.take(3).toList(),
            onScan: onScan,
            onReportTap: onReportTap,
            onSeeAllReports: () => onNavChange(1),
            onNotifications: onNotifications,
            onStatTap: onStatTap);
      case 1:
        return ReportsScreen(reports: reports, onReportTap: onReportTap);
      case 3:
        return SyncScreen(status: syncStatus, onSync: () {});
      case 4:
        return ProfileScreen(
            user: user,
            onLogout: onLogout,
            onPersonalData: onPersonalData,
            onNotifications: onNotifications,
            onSecurity: onSettings,
            onMonthlyReports: onMonthlyReports,
            onSetLocale: onSetLocale,
            currentLocale: currentLocale);
      default:
        return HomeScreen(
            user: user,
            stats: stats,
            recentReports: reports.take(3).toList(),
            onScan: onScan,
            onReportTap: onReportTap,
            onSeeAllReports: () => onNavChange(1),
            onNotifications: onNotifications,
            onStatTap: onStatTap);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: _screen(l),
      bottomNavigationBar: AppBottomNav(
          currentIndex: navIndex == 2 ? 0 : navIndex, onTap: onNavChange, l: l),
    );
  }
}
