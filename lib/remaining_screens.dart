import 'package:access_track/app_localizations.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:access_track/core/modals/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/widgets/widgets.dart';

// ═══════════════════════════════════════════════════════
//  SCREEN 8: REPORTS — with period filter + rich cards
// ═══════════════════════════════════════════════════════
class ReportsScreen extends StatefulWidget {
  final List<ReportModel> reports;
  final Function(ReportModel) onReportTap;

  const ReportsScreen({super.key, required this.reports, required this.onReportTap});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  late TabController _periodTabs;
  String _statusFilter = 'all';
  String _query = '';

  // Period tabs: all / today / week / month / year
  final _periods = ['all', 'today', 'week', 'month', 'year'];

  @override
  void initState() {
    super.initState();
    _periodTabs = TabController(length: 5, vsync: this);
    _periodTabs.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _periodTabs.dispose();
    super.dispose();
  }

  String get _currentPeriod => _periods[_periodTabs.index];

  List<ReportModel> get _filtered {
    final now = DateTime.now();
    return widget.reports.where((r) {
      // Period filter
      bool matchPeriod;
      switch (_currentPeriod) {
        case 'today':
          matchPeriod = r.createdAt.day == now.day && r.createdAt.month == now.month && r.createdAt.year == now.year;
          break;
        case 'week':
          matchPeriod = now.difference(r.createdAt).inDays <= 7;
          break;
        case 'month':
          matchPeriod = r.createdAt.month == now.month && r.createdAt.year == now.year;
          break;
        case 'year':
          matchPeriod = r.createdAt.year == now.year;
          break;
        default:
          matchPeriod = true;
      }
      // Status filter
      final matchStatus = _statusFilter == 'all' || r.result == _statusFilter;
      // Search filter
      final q = _query.toLowerCase();
      final matchQ = _query.isEmpty ||
          r.deviceName.toLowerCase().contains(q) ||
          r.reportNumber.toLowerCase().contains(q) ||
          r.deviceCode.toLowerCase().contains(q) ||
          r.locationText.toLowerCase().contains(q);
      return matchPeriod && matchStatus && matchQ;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: Column(
        children: [
          // ── Header ────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primaryDark, AppColors.primaryLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(children: [
                      Expanded(child: Text(l.reportsLog, style: AppText.h3.copyWith(color: Colors.white))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                        child: Text('${filtered.length} ${l.isAr ? 'تقرير' : 'reports'}', style: AppText.small.copyWith(color: Colors.white70)),
                      ),
                    ]),
                  ),
                  // Search
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      textDirection: l.isAr ? TextDirection.rtl : TextDirection.ltr,
                      style: AppText.body,
                      decoration: InputDecoration(
                        hintText: l.searchRpts,
                        prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textHint),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(icon: const Icon(Icons.clear_rounded, size: 18, color: AppColors.textHint), onPressed: () { _searchCtrl.clear(); setState(() => _query = ''); })
                            : null,
                        fillColor: Colors.white, filled: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  // Period tabs
                  TabBar(
                    controller: _periodTabs,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    indicatorColor: AppColors.accent,
                    indicatorWeight: 3,
                    labelColor: AppColors.accent,
                    unselectedLabelColor: Colors.white54,
                    labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700),
                    unselectedLabelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                    tabs: [
                      Tab(text: l.filterAll),
                      Tab(text: l.filterToday),
                      Tab(text: l.filterWeek),
                      Tab(text: l.filterMonth),
                      Tab(text: l.filterYear),
                    ],
                  ),
                  // Status filter row
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      reverse: l.isAr,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      children: [
                        _Chip(l.filterAll,    'all',         _statusFilter, () => setState(() => _statusFilter = 'all')),
                        _Chip(l.filterGood,   'good',        _statusFilter, () => setState(() => _statusFilter = 'good')),
                        _Chip(l.filterFaulty, 'faulty',      _statusFilter, () => setState(() => _statusFilter = 'faulty')),
                        _Chip(l.filterMaint,  'maintenance', _statusFilter, () => setState(() => _statusFilter = 'maintenance')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
          // ── List ──────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState(l: l)
                : ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) => ReportCard(
                      report: filtered[i], l: l,
                      onTap: () => widget.onReportTap(filtered[i]),
                    )
                    .animate(delay: Duration(milliseconds: i * 50))
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.06),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label, value, current;
  final VoidCallback onTap;
  const _Chip(this.label, this.value, this.current, this.onTap);

  @override
  Widget build(BuildContext context) {
    final sel = current == value;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: sel ? AppColors.accent : Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo', fontSize: 13,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
            color: sel ? AppColors.primary : Colors.white70,
          ),
        ),
      ),
    );
  }
}

// ── Rich Report Card ────────────────────────────────────
class ReportCard extends StatelessWidget {
  final ReportModel report;
  final AppLocalizations l;
  final VoidCallback onTap;

  const ReportCard({super.key, required this.report, required this.l, required this.onTap});

  String _timeLabel() {
    final now = DateTime.now();
    final d = report.createdAt;
    final isToday = d.day == now.day && d.month == now.month;
    final isYest  = now.difference(d).inDays == 1;
    final hm = '${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
    final ap = d.hour < 12 ? (l.isAr ? 'ص' : 'AM') : (l.isAr ? 'م' : 'PM');
    if (isToday) return '${l.todayLbl} $hm $ap';
    if (isYest)  return '${l.yesterdayLbl} $hm $ap';
    final months = l.isAr
        ? ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر']
        : ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day} ${months[d.month - 1]}';
  }

  Color get _resultColor {
    switch (report.result) {
      case 'good':        return AppColors.success;
      case 'faulty':      return AppColors.error;
      case 'maintenance': return AppColors.warning;
      case 'minor':       return AppColors.maintenance;
      default:            return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Device icon with colored border
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(
                      color: _resultColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _resultColor.withOpacity(0.25), width: 1.5),
                    ),
                    child: Icon(_deviceIcon(report.deviceType), color: _resultColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(report.deviceName, style: AppText.bodyMed, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        // Device code badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceGrey,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            report.deviceCode.isNotEmpty ? report.deviceCode : report.deviceId,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusBadge(label: l.statusLabel(report.result), type: statusFromString(report.result), isSmall: true),
                      const SizedBox(height: 5),
                      Text(_timeLabel(), style: AppText.caption),
                    ],
                  ),
                ],
              ),
            ),

            // ── Report number + inspector ─────────────
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceGrey,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded, size: 14, color: AppColors.textHint),
                  const SizedBox(width: 6),
                  Text(report.reportNumber, style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: AppColors.accent)),
                  const Spacer(),
                  const Icon(Icons.person_outline_rounded, size: 14, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Text(report.inspectorName, style: AppText.small),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Location row ──────────────────────────
            if (report.locationText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 14, color: AppColors.accent),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        report.locationText,
                        style: AppText.small,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // GPS coords
                    Text(
                      '${report.latitude.toStringAsFixed(3)}°N',
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.textHint),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 10),

            // ── Notes ─────────────────────────────────
            if (report.notes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _resultColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border(right: BorderSide(color: _resultColor, width: 3)),
                  ),
                  child: Text(
                    report.notes,
                    style: AppText.small.copyWith(height: 1.5),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

            // ── Photo strip (if any) ───────────────────
            if (report.imageUrl != null) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 90,
                    color: AppColors.surfaceGrey,
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            color: AppColors.borderLight,
                            child: const Icon(Icons.image_rounded, size: 32, color: AppColors.textHint),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            // ── Map mini-preview ───────────────────────
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 72,
                  child: _MapMini(lat: report.latitude, lng: report.longitude, label: report.building),
                ),
              ),
            ),

            // ── Footer ────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Row(
                children: [
                  Text(
                    '${report.floor.isNotEmpty ? report.floor : ""}',
                    style: AppText.caption,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.isAr ? 'عرض التفاصيل' : 'View Details',
                          style: AppText.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AppColors.primary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _deviceIcon(String type) {
    switch (type) {
      case 'computer':       return Icons.computer_rounded;
      case 'laptop':         return Icons.laptop_rounded;
      case 'printer':        return Icons.print_rounded;
      case 'camera':         return Icons.videocam_rounded;
      case 'access_control': return Icons.sensor_door_rounded;
      case 'projector':      return Icons.cast_rounded;
      default:               return Icons.devices_other_rounded;
    }
  }
}

// ── Map mini widget ──────────────────────────────────────
class _MapMini extends StatelessWidget {
  final double lat, lng;
  final String label;
  const _MapMini({required this.lat, required this.lng, required this.label});

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      CustomPaint(painter: _GridPainter(), child: const SizedBox.expand()),
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(label.isNotEmpty ? label : '—', style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, color: Colors.white)),
            ),
            Container(width: 2, height: 8, color: AppColors.primary),
            Container(
              width: 10, height: 10,
              decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
      Positioned(
        bottom: 4, right: 6,
        child: Text(
          '${lat.toStringAsFixed(4)}°N, ${lng.toStringAsFixed(4)}°E',
          style: const TextStyle(fontFamily: 'monospace', fontSize: 9, color: AppColors.textHint),
        ),
      ),
    ],
  );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = const Color(0xFFE8EDF2));
    final p = Paint()..color = Colors.grey.withOpacity(0.12)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 14) canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    for (double y = 0; y < size.height; y += 14) canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }
  @override bool shouldRepaint(_) => false;
}

class _EmptyState extends StatelessWidget {
  final AppLocalizations l;
  const _EmptyState({required this.l});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.search_off_rounded, size: 60, color: AppColors.textHint),
      const SizedBox(height: 12),
      Text(l.noResults, style: AppText.body.copyWith(color: AppColors.textSecondary)),
      const SizedBox(height: 4),
      Text(l.tryFilter, style: AppText.small),
    ]),
  );
}

// ═══════════════════════════════════════════════════════
//  SCREEN 9: PROFILE
// ═══════════════════════════════════════════════════════
class ProfileScreen extends StatelessWidget {
  final UserModel user;
  final VoidCallback onLogout, onPersonalData, onNotifications, onSecurity, onMonthlyReports;
  final void Function(Locale) onSetLocale;
  final Locale currentLocale;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onPersonalData,
    required this.onNotifications,
    required this.onSecurity,
    required this.onMonthlyReports,
    required this.onSetLocale,
    required this.currentLocale,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryLight],
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.accent,
                        child: Text(
                          user.name.length >= 2 ? user.name.substring(0, 2) : user.name,
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(user.name, style: AppText.h3.copyWith(color: Colors.white)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                        child: Text('${l.roleLabel(user.role)} — ${l.isAr ? "منطقة" : "Region:"} ${user.region}', style: AppText.small.copyWith(color: Colors.white70)),
                      ),
                      const SizedBox(height: 6),
                      Text('${l.employeeIdLbl}: ${user.employeeId}', style: AppText.caption.copyWith(color: Colors.white38)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Stats
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                    child: Row(
                      children: [
                        _StatPill(user.totalInspections.toString(), l.totalInsp),
                        _Vdiv(),
                        _StatPill(user.monthInspections.toString(), l.thisMonth),
                        _Vdiv(),
                        _StatPill('${user.completionRate.toStringAsFixed(0)}%', l.completionRate, green: true),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms),

                  const SizedBox(height: 14),

                  // Menu
                  _MenuCard(items: [
                    _MI(Icons.person_outline_rounded,  l.personalData,   onPersonalData,   AppColors.info),
                    _MI(Icons.notifications_outlined,  l.notifSettings,  onNotifications,  AppColors.warning),
                    _MI(Icons.lock_outline_rounded,    l.security,       onSecurity,       AppColors.maintenance),
                    _MI(Icons.bar_chart_rounded,       l.monthlyReports, onMonthlyReports, AppColors.success),
                  ]).animate(delay: 80.ms).fadeIn().slideY(begin: 0.08),

                  const SizedBox(height: 12),

                  // Language switcher
                  _LangCard(
                    l: l,
                    currentLocale: currentLocale,
                    onSetLocale: onSetLocale,
                  ).animate(delay: 130.ms).fadeIn().slideY(begin: 0.08),

                  const SizedBox(height: 12),

                  // Logout
                  GestureDetector(
                    onTap: onLogout,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.errorLight),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(color: AppColors.errorLight, borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                          ),
                          const SizedBox(width: 14),
                          Text(l.logout, style: AppText.body.copyWith(color: AppColors.error, fontWeight: FontWeight.w600)),
                          const Spacer(),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.error, size: 20),
                        ],
                      ),
                    ),
                  ).animate(delay: 180.ms).fadeIn(),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String value, label;
  final bool green;
  const _StatPill(this.value, this.label, {this.green = false});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(children: [
      Text(value, style: AppText.h3.copyWith(color: green ? AppColors.success : null)),
      const SizedBox(height: 4),
      Text(label, style: AppText.caption, textAlign: TextAlign.center),
    ]),
  );
}

class _Vdiv extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(width: 1, height: 40, color: AppColors.border);
}

class _MenuCard extends StatelessWidget {
  final List<_MI> items;
  const _MenuCard({required this.items});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(
      children: items.asMap().entries.map((e) {
        final isLast = e.key == items.length - 1;
        return Column(
          children: [
            GestureDetector(
              onTap: e.value.onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: e.value.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                    child: Icon(e.value.icon, color: e.value.color, size: 18),
                  ),
                  const SizedBox(width: 14),
                  Text(e.value.label, style: AppText.body),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 20),
                ]),
              ),
            ),
            if (!isLast) const Divider(height: 1, indent: 66, color: AppColors.border),
          ],
        );
      }).toList(),
    ),
  );
}

class _MI {
  final IconData icon; final String label; final VoidCallback onTap; final Color color;
  const _MI(this.icon, this.label, this.onTap, this.color);
}

// ── Language Switcher ────────────────────────────────────
class _LangCard extends StatelessWidget {
  final AppLocalizations l;
  final Locale currentLocale;
  final void Function(Locale) onSetLocale;
  const _LangCard({required this.l, required this.currentLocale, required this.onSetLocale});

  @override
  Widget build(BuildContext context) {
    final isAr = currentLocale.languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.language_rounded, color: AppColors.accent, size: 18)),
            const SizedBox(width: 14),
            Text(l.language, style: AppText.body),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _LangBtn(label: 'العربية', flag: '🇪🇬', sel: isAr,  onTap: () => onSetLocale(const Locale('ar', 'EG')))),
            const SizedBox(width: 10),
            Expanded(child: _LangBtn(label: 'English',  flag: '🇺🇸', sel: !isAr, onTap: () => onSetLocale(const Locale('en', 'US')))),
          ]),
        ],
      ),
    );
  }
}

class _LangBtn extends StatelessWidget {
  final String label, flag;
  final bool sel;
  final VoidCallback onTap;
  const _LangBtn({required this.label, required this.flag, required this.sel, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: sel ? AppColors.primary : AppColors.surfaceGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: sel ? AppColors.primary : AppColors.border, width: sel ? 2 : 1),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(flag, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: sel ? FontWeight.w700 : FontWeight.w400, color: sel ? Colors.white : AppColors.textSecondary)),
        if (sel) ...[const SizedBox(width: 6), const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 16)],
      ]),
    ),
  );
}

// ═══════════════════════════════════════════════════════
//  SCREEN 10: OFFLINE SYNC
// ═══════════════════════════════════════════════════════
class SyncScreen extends StatelessWidget {
  final SyncStatusModel status;
  final VoidCallback onSync;
  const SyncScreen({super.key, required this.status, required this.onSync});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.syncTitle, style: AppText.h4.copyWith(color: Colors.white)),
            if (status.lastSyncTime != null)
              Text(l.lastSyncFmt(status.lastSyncTime!), style: AppText.caption.copyWith(color: Colors.white54)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Status card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: status.isConnected ? AppColors.successLight : AppColors.errorLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  status.isConnected ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                  color: status.isConnected ? AppColors.success : AppColors.error,
                  size: 40,
                ),
              ).animate().scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),

              const SizedBox(height: 16),
              Text(
                status.isConnected ? l.connected : (l.isAr ? 'غير متصل' : 'Disconnected'),
                style: AppText.h4.copyWith(color: status.isConnected ? AppColors.success : AppColors.error),
              ),
              if (status.isConnected) ...[
                const SizedBox(height: 4),
                Text(l.isAr ? 'الشبكة: Wi-Fi — الوزارة' : 'Network: Wi-Fi — Ministry', style: AppText.small),
              ],
              const SizedBox(height: 20),
              Row(children: [
                _SyncCnt(status.synced.toString(), l.synced, AppColors.success, AppColors.successLight),
                const SizedBox(width: 12),
                _SyncCnt(status.pending.toString(), l.waiting, AppColors.warning, AppColors.warningLight),
                const SizedBox(width: 12),
                _SyncCnt(status.failed.toString(), l.failed, AppColors.error, AppColors.errorLight),
              ]),
            ]),
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: status.isConnected ? onSync : null,
            icon: const Icon(Icons.sync_rounded, size: 20),
            label: Text(l.syncNow),
          ).animate(delay: 150.ms).fadeIn(),

          const SizedBox(height: 16),

          if (status.pendingItems.isNotEmpty) ...[
            SectionHeader(title: l.pending, icon: Icons.hourglass_empty_rounded),
            const SizedBox(height: 10),
            ...status.pendingItems.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PendingCard(item: e.value, l: l)
              .animate(delay: Duration(milliseconds: 200 + e.key * 60)).fadeIn().slideY(begin: 0.1),
            )),
          ],

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.infoLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.info.withOpacity(0.2)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline_rounded, color: AppColors.info, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.offlineMode, style: AppText.bodyMed.copyWith(color: AppColors.info)),
                const SizedBox(height: 4),
                Text(l.offlineNote, style: AppText.small.copyWith(height: 1.6)),
              ])),
            ]),
          ).animate(delay: 350.ms).fadeIn(),

          const SizedBox(height: 100),
        ]),
      ),
    );
  }
}

class _SyncCnt extends StatelessWidget {
  final String count, label; final Color color, bg;
  const _SyncCnt(this.count, this.label, this.color, this.bg);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Text(count, style: TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 4),
        Text(label, style: AppText.small),
      ]),
    ),
  );
}

class _PendingCard extends StatelessWidget {
  final PendingSyncItem item; final AppLocalizations l;
  const _PendingCard({required this.item, required this.l});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: item.isFailed ? AppColors.errorLight : AppColors.border),
    ),
    child: Row(children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: item.isFailed ? AppColors.error : AppColors.warning, shape: BoxShape.circle)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.deviceName, style: AppText.bodyMed),
        const SizedBox(height: 2),
        Text(item.location, style: AppText.small),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('${item.sizeMb} MB', style: AppText.caption),
        const SizedBox(height: 4),
        Text(
          '${l.isAr ? "انتظار" : "Waiting"} — ${item.queuedAt.hour.toString().padLeft(2,'0')}:${item.queuedAt.minute.toString().padLeft(2,'0')}',
          style: AppText.caption,
        ),
      ]),
    ]),
  );
}