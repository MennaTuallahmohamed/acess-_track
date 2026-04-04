import 'package:access_track/app_localizations.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:access_track/core/modals/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:access_track/core/widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  final UserModel user;
  final TodayStats stats;
  final List<ReportModel> recentReports;
  final VoidCallback onScan;
  final Function(ReportModel) onReportTap;
  final VoidCallback onSeeAllReports;
  final VoidCallback onNotifications;
  final Function(String) onStatTap;

  const HomeScreen({
    required this.user,
    required this.stats,
    required this.recentReports,
    required this.onScan,
    required this.onReportTap,
    required this.onSeeAllReports,
    required this.onNotifications,
    required this.onStatTap,
    super.key,
  });

  void _showStatDetails(BuildContext context, String type) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _StatDetailSheet(
        type: type,
        stats: stats,
        l: l,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────
          SliverAppBar(
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.primary,
            title: Text(
              l.appName,
              style: AppText.h3.copyWith(color: Colors.white),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                ),
                onPressed: onNotifications,
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Greeting Card ────────────────────────
                  _GreetingCard(user: user, l: l).animate().fadeIn(),

                  const SizedBox(height: 24),

                  // ── Stats Grid ───────────────────────────
                  // FIX: استبدلنا GridView بـ Column + Row
                  // علشان نتجنب overflow ونتحكم في الارتفاع بشكل صح
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _TapStatCard(
                              icon: Icons.computer_rounded,
                              value: stats.totalInspected.toString(),
                              label: 'إجمالي',
                              iconColor: AppColors.info,
                              iconBg: AppColors.infoLight,
                              onTap: () {
                                _showStatDetails(context, 'total');
                                onStatTap('total');
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _TapStatCard(
                              icon: Icons.check_circle_rounded,
                              value: stats.good.toString(),
                              label: 'سليمة',
                              iconColor: AppColors.success,
                              iconBg: AppColors.successLight,
                              onTap: () {
                                _showStatDetails(context, 'good');
                                onStatTap('good');
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _TapStatCard(
                              icon: Icons.build_rounded,
                              value: stats.needsMaintenance.toString(),
                              label: 'صيانة',
                              iconColor: AppColors.warning,
                              iconBg: AppColors.warningLight,
                              onTap: () {
                                _showStatDetails(context, 'maintenance');
                                onStatTap('maintenance');
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _TapStatCard(
                              icon: Icons.warning_rounded,
                              value: stats.underReview.toString(),
                              label: 'قيد المراجعة',
                              iconColor: AppColors.error,
                              iconBg: AppColors.errorLight,
                              onTap: () {
                                _showStatDetails(context, 'review');
                                onStatTap('review');
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ── Recent Reports ───────────────────────
                  if (recentReports.isNotEmpty) ...[
                    SectionHeader(
                      title: 'آخر التقارير',
                      actionLabel: 'عرض الكل',
                      onAction: onSeeAllReports,
                    ),
                    const SizedBox(height: 12),
                    ...recentReports.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _RecentTile(
                          report: r,
                          l: l,
                          onTap: () => onReportTap(r),
                        ),
                      ),
                    ),
                  ] else
                    _EmptyHome(l: l),

                  // ── Bottom padding for FAB ───────────────
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: onScan,
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.qr_code_rounded, color: AppColors.primary),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  TAPPABLE STAT CARD — FIX: ارتفاع ثابت + layout صح
// ═══════════════════════════════════════════════════════
class _TapStatCard extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color iconColor, iconBg;
  final VoidCallback onTap;

  const _TapStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          // FIX: ارتفاع ثابت يكفي كل المحتوى
          height: 140,
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              // FIX: crossAxisAlignment start + mainAxisAlignment start
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Icon Container
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const Spacer(),
                // Value
                Text(
                  value,
                  style: AppText.h2.copyWith(
                    color: AppColors.primary,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                // Label
                Text(
                  label,
                  style: AppText.small.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  STAT DETAIL BOTTOM SHEET
// ═══════════════════════════════════════════════════════
class _StatDetailSheet extends StatelessWidget {
  final String type;
  final TodayStats stats;
  final AppLocalizations l;

  const _StatDetailSheet({
    required this.type,
    required this.stats,
    required this.l,
  });

  String _getTitle() {
    switch (type) {
      case 'total':       return 'إجمالي الأجهزة المفتشة';
      case 'good':        return 'الأجهزة السليمة';
      case 'maintenance': return 'الأجهزة التي تحتاج صيانة';
      case 'review':      return 'الأجهزة قيد المراجعة';
      default:            return 'البيانات';
    }
  }

  String _getDescription() {
    switch (type) {
      case 'total':       return 'عدد الأجهزة التي تم فحصها اليوم';
      case 'good':        return 'الأجهزة التي تعمل بكفاءة بدون مشاكل';
      case 'maintenance': return 'الأجهزة التي تحتاج إلى صيانة دورية';
      case 'review':      return 'الأجهزة التي تحتاج إلى مراجعة نهائية';
      default:            return '';
    }
  }

  int _getValue() {
    switch (type) {
      case 'total':       return stats.totalInspected;
      case 'good':        return stats.good;
      case 'maintenance': return stats.needsMaintenance;
      case 'review':      return stats.underReview;
      default:            return 0;
    }
  }

  Color _getColor() {
    switch (type) {
      case 'total':       return AppColors.info;
      case 'good':        return AppColors.success;
      case 'maintenance': return AppColors.warning;
      case 'review':      return AppColors.error;
      default:            return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = _getValue();
    final color = _getColor();

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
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
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _getTitle(),
                          style: AppText.h3.copyWith(color: AppColors.primary),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          value.toString(),
                          style: AppText.h1.copyWith(
                            color: color,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _getDescription(),
                          style: AppText.body
                              .copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Details
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(20),
                children: [
                  _DetailRow(
                    label: 'التاريخ',
                    value:
                        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    label: 'الوقت',
                    value:
                        '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(label: 'الحالة', value: _getTitle()),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'تم',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppText.body.copyWith(color: AppColors.textSecondary)),
        Text(value,
            style: AppText.bodyMed.copyWith(color: AppColors.primary)),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════
//  GREETING CARD
// ═══════════════════════════════════════════════════════
class _GreetingCard extends StatelessWidget {
  final UserModel user;
  final AppLocalizations l;
  const _GreetingCard({required this.user, required this.l});

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'صباح الخير';
    if (h < 17) return 'مساء الخير';
    return 'مساء النور';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting,
                  style: AppText.body.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Text(
                  user.name,
                  style: AppText.h2.copyWith(
                    color: Colors.white,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${user.region} — ${user.displayRole}',
                    style: AppText.small.copyWith(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.home_work_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  RECENT REPORT TILE
// ═══════════════════════════════════════════════════════
class _RecentTile extends StatelessWidget {
  final ReportModel report;
  final AppLocalizations l;
  final VoidCallback onTap;

  const _RecentTile({
    required this.report,
    required this.l,
    required this.onTap,
  });

  String _timeLabel(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24)   return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7)     return 'منذ ${diff.inDays} يوم';
    return '${d.day}/${d.month}/${d.year}';
  }

  Color _resultColor(String r) {
    switch (r) {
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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Device icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _resultColor(report.result).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.computer_rounded,
                    color: _resultColor(report.result),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.deviceName,
                        style: AppText.bodyMed,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        report.deviceCode.isNotEmpty
                            ? report.deviceCode
                            : report.reportNumber,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: report.resultAr,
                  type: statusFromString(report.result),
                  isSmall: true,
                ),
              ],
            ),
            if (report.locationText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on_rounded,
                      size: 13, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      report.locationText,
                      style: AppText.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    size: 13, color: AppColors.textHint),
                const SizedBox(width: 4),
                Text(
                  _timeLabel(report.createdAt),
                  style: AppText.caption.copyWith(color: AppColors.textHint),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  EMPTY STATE
// ═══════════════════════════════════════════════════════
class _EmptyHome extends StatelessWidget {
  final AppLocalizations l;
  const _EmptyHome({required this.l});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceGrey,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.inbox_rounded,
                size: 40,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد تقارير حتى الآن',
              style: AppText.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'ابدأ بمسح باركود أول جهاز',
              style: AppText.small.copyWith(color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}