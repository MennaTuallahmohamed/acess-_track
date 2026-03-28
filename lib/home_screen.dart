import 'package:access_track/app_localizations.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:access_track/core/modals/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/widgets/widgets.dart';

// ═══════════════════════════════════════════════════════
//  SCREEN 3: HOME DASHBOARD
// ═══════════════════════════════════════════════════════
class HomeScreen extends StatelessWidget {
  final UserModel user;
  final TodayStats stats;
  final List<ReportModel> recentReports;
  final VoidCallback onScan;
  final Function(ReportModel) onReportTap;
  final VoidCallback onSeeAllReports;
  final VoidCallback onNotifications;

  const HomeScreen({
    super.key,
    required this.user,
    required this.stats,
    required this.recentReports,
    required this.onScan,
    required this.onReportTap,
    required this.onSeeAllReports,
    required this.onNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            snap: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.appName, style: AppText.h4.copyWith(color: Colors.white)),
                Text('${l.ministry} — ${l.isAr ? "القاهرة" : "Cairo"}', style: AppText.caption.copyWith(color: Colors.white54)),
              ],
            ),
            actions: [
              IconButton(
                icon: Badge(
                  label: const Text('2'),
                  child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                ),
                onPressed: onNotifications,
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () {},
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.accent,
                    child: Text(
                      user.name.length >= 2 ? user.name.substring(0, 2) : user.name,
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting card
                  _GreetingCard(user: user, l: l)
                  .animate().fadeIn(duration: 500.ms).slideY(begin: 0.15),

                  const SizedBox(height: 24),

                  SectionHeader(title: l.todayStats, icon: Icons.bar_chart_rounded)
                  .animate(delay: 100.ms).fadeIn(),
                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12, crossAxisSpacing: 12,
                    childAspectRatio: 1.3,
                    children: [
                      StatCard(
                        icon: Icons.computer_rounded,
                        value: stats.totalInspected.toString(),
                        label: l.isAr ? 'جهاز تم فحصه' : 'Devices Inspected',
                        iconColor: AppColors.info, iconBg: AppColors.infoLight,
                      ),
                      StatCard(
                        icon: Icons.check_circle_outline_rounded,
                        value: stats.good.toString(),
                        label: l.statusGood,
                        iconColor: AppColors.success, iconBg: AppColors.successLight,
                      ),
                      StatCard(
                        icon: Icons.warning_amber_rounded,
                        value: stats.needsMaintenance.toString(),
                        label: l.isAr ? 'يحتاج صيانة' : 'Needs Maintenance',
                        iconColor: AppColors.error, iconBg: AppColors.errorLight,
                      ),
                      StatCard(
                        icon: Icons.access_time_rounded,
                        value: stats.underReview.toString(),
                        label: l.statusReview,
                        iconColor: AppColors.maintenance, iconBg: AppColors.maintenanceLight,
                      ),
                    ],
                  ).animate(delay: 150.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1),

                  const SizedBox(height: 24),

                  SectionHeader(
                    title: l.recentInsp,
                    icon: Icons.history_rounded,
                    actionLabel: l.viewAll,
                    onAction: onSeeAllReports,
                  ).animate(delay: 250.ms).fadeIn(),
                  const SizedBox(height: 12),

                  if (recentReports.isEmpty)
                    _EmptyHome(l: l)
                  else
                    ...recentReports.asMap().entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _RecentTile(report: e.value, l: l, onTap: () => onReportTap(e.value))
                      .animate(delay: Duration(milliseconds: 300 + e.key * 80))
                      .fadeIn(duration: 350.ms).slideX(begin: 0.1),
                    )),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onScan,
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: Text(l.scanDevice, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 15)),
        elevation: 4,
      ).animate(delay: 400.ms).fadeIn().scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  final UserModel user;
  final AppLocalizations l;
  const _GreetingCard({required this.user, required this.l});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [AppColors.primaryDark, AppColors.primaryLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.greeting(), style: AppText.small.copyWith(color: Colors.white54)),
          const SizedBox(height: 4),
          Text(user.name, style: AppText.h3.copyWith(color: Colors.white, fontSize: 20)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text('${l.roleLabel(user.role)} — ${l.isAr ? "منطقة" : ""} ${user.region}', style: AppText.small.copyWith(color: Colors.white70)),
          ),
        ]),
      ),
      Container(
        width: 56, height: 56,
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.home_work_rounded, color: Colors.white, size: 28),
      ),
    ]),
  );
}

class _RecentTile extends StatelessWidget {
  final ReportModel report; final AppLocalizations l; final VoidCallback onTap;
  const _RecentTile({required this.report, required this.l, required this.onTap});

  String _tl() {
    final diff = DateTime.now().difference(report.createdAt);
    if (diff.inMinutes < 60) return l.isAr ? 'منذ ${diff.inMinutes} دقيقة' : '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${l.todayLbl} ${report.createdAt.hour}:${report.createdAt.minute.toString().padLeft(2,"0")}';
    return l.yesterdayLbl;
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        DeviceTypeIcon(type: report.deviceType, size: 44),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(report.deviceName, style: AppText.bodyMed, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(report.reportNumber, style: AppText.small),
          if (report.locationText.isNotEmpty) ...[
            const SizedBox(height: 2),
            Row(children: [
              const Icon(Icons.location_on_rounded, size: 11, color: AppColors.textHint),
              const SizedBox(width: 3),
              Expanded(child: Text(report.locationText, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
          ],
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(_tl(), style: AppText.caption),
          const SizedBox(height: 6),
          StatusBadge(label: l.statusLabel(report.result), type: statusFromString(report.result), isSmall: true),
        ]),
      ]),
    ),
  );
}

class _EmptyHome extends StatelessWidget {
  final AppLocalizations l;
  const _EmptyHome({required this.l});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(32),
    decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(children: [
      const Icon(Icons.inbox_rounded, size: 48, color: AppColors.textHint),
      const SizedBox(height: 12),
      Text(l.noInspToday, style: AppText.body.copyWith(color: AppColors.textSecondary)),
      const SizedBox(height: 4),
      Text(l.startScan, style: AppText.small),
    ]),
  );
}