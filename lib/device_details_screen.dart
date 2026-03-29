import 'package:access_track/core/app_theme.dart';
import 'package:access_track/core/modals/models.dart';
import 'package:access_track/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

// ══════════════════════════════════════════════════════════
//  DEVICE DETAILS SCREEN
//  يُفتح بعد مسح الباركود — يعرض كل معلومات الجهاز
// ══════════════════════════════════════════════════════════
class DeviceDetailsScreen extends StatelessWidget {
  final DeviceModel device;
  final VoidCallback onBack;
  final VoidCallback onStartInspection;

  const DeviceDetailsScreen({
    super.key,
    required this.device,
    required this.onBack,
    required this.onStartInspection,
  });

  // ── Status helpers ──────────────────────────────────────
  Color _statusColor() {
    switch (device.status) {
      case 'good':        return AppColors.success;
      case 'maintenance': return AppColors.warning;
      case 'review':      return AppColors.info;
      case 'faulty':      return AppColors.error;
      default:            return AppColors.textSecondary;
    }
  }

  Color _statusBg() {
    switch (device.status) {
      case 'good':        return AppColors.successLight;
      case 'maintenance': return AppColors.maintenanceLight;
      case 'review':      return AppColors.infoLight;
      case 'faulty':      return AppColors.errorLight;
      default:            return AppColors.borderLight;
    }
  }

  IconData _statusIcon() {
    switch (device.status) {
      case 'good':        return Icons.check_circle_rounded;
      case 'maintenance': return Icons.build_rounded;
      case 'review':      return Icons.pending_rounded;
      case 'faulty':      return Icons.cancel_rounded;
      default:            return Icons.help_outline_rounded;
    }
  }

  // ── Device type icon ────────────────────────────────────
  IconData _typeIcon() {
    switch (device.type) {
      case 'computer':       return Icons.computer_rounded;
      case 'laptop':         return Icons.laptop_rounded;
      case 'printer':        return Icons.print_rounded;
      case 'camera':         return Icons.videocam_rounded;
      case 'access_control': return Icons.sensor_door_rounded;
      case 'projector':      return Icons.cast_rounded;
      case 'scanner':        return Icons.document_scanner_rounded;
      default:               return Icons.devices_other_rounded;
    }
  }

  // ── Last inspection label ───────────────────────────────
  String _lastInspectionLabel() {
    if (device.lastInspectionDate == null) return 'لم يتم الفحص مسبقاً';
    final diff = DateTime.now().difference(device.lastInspectionDate!);
    if (diff.inDays == 0) return 'اليوم';
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 30) return 'منذ ${diff.inDays} يوم';
    if (diff.inDays < 365) return 'منذ ${(diff.inDays / 30).floor()} شهر';
    return 'منذ ${(diff.inDays / 365).floor()} سنة';
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '—';
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor();

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: CustomScrollView(
        slivers: [
          // ── Sliver App Bar with device hero ──────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white),
              onPressed: onBack,
            ),
            actions: [
              // Copy code button
              IconButton(
                icon: const Icon(Icons.copy_rounded, color: Colors.white),
                tooltip: 'نسخ الكود',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: device.code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم نسخ ${device.code}',
                        style: const TextStyle(fontFamily: 'Cairo'),
                      ),
                      backgroundColor: AppColors.primary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Device Icon
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 1.5),
                        ),
                        child: Icon(_typeIcon(), color: Colors.white, size: 36),
                      ).animate().scale(duration: 300.ms),
                      const SizedBox(height: 12),
                      Text(
                        device.name,
                        style: AppText.h3.copyWith(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      // Barcode chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.accent.withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.qr_code_rounded,
                                color: AppColors.accentLight, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              device.code,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accentLight,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Status Banner ───────────────────────
                  _StatusBanner(
                    color: statusColor,
                    bg: _statusBg(),
                    icon: _statusIcon(),
                    label: device.statusAr,
                    lastInspection: _lastInspectionLabel(),
                    inspectorName: device.lastInspectorName,
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

                  const SizedBox(height: 16),

                  // ── Device Info Card ────────────────────
                  _SectionCard(
                    title: 'معلومات الجهاز',
                    icon: Icons.info_outline_rounded,
                    child: Column(
                      children: [
                        _InfoRow(
                          label: 'نوع الجهاز',
                          value: device.typeAr,
                          icon: Icons.category_rounded,
                        ),
                        _InfoRow(
                          label: 'الماركة',
                          value: device.brand.isNotEmpty ? device.brand : '—',
                          icon: Icons.business_rounded,
                        ),
                        _InfoRow(
                          label: 'كود الجهاز',
                          value: device.code,
                          icon: Icons.qr_code_rounded,
                          isCode: true,
                        ),
                        _InfoRow(
                          label: 'الحالة الحالية',
                          value: device.statusAr,
                          icon: _statusIcon(),
                          valueColor: statusColor,
                          isLast: true,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 150.ms),

                  const SizedBox(height: 12),

                  // ── Location Card ───────────────────────
                  _SectionCard(
                    title: 'الموقع',
                    icon: Icons.location_on_rounded,
                    child: Column(
                      children: [
                        _InfoRow(
                          label: 'المبنى',
                          value: device.building.isNotEmpty
                              ? device.building
                              : '—',
                          icon: Icons.domain_rounded,
                        ),
                        _InfoRow(
                          label: 'الطابق',
                          value: device.floor.isNotEmpty ? device.floor : '—',
                          icon: Icons.layers_rounded,
                        ),
                        _InfoRow(
                          label: 'الغرفة / المكتب',
                          value: device.room.isNotEmpty ? device.room : '—',
                          icon: Icons.meeting_room_rounded,
                        ),
                        _InfoRow(
                          label: 'العنوان الكامل',
                          value: device.location,
                          icon: Icons.place_rounded,
                          isLast: true,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 12),

                  // ── GPS Card (if available) ─────────────
                  if (device.latitude != null && device.longitude != null)
                    _SectionCard(
                      title: 'الإحداثيات',
                      icon: Icons.gps_fixed_rounded,
                      child: Column(
                        children: [
                          _InfoRow(
                            label: 'خط العرض',
                            value: device.latitude!.toStringAsFixed(6),
                            icon: Icons.south_rounded,
                            isCode: true,
                          ),
                          _InfoRow(
                            label: 'خط الطول',
                            value: device.longitude!.toStringAsFixed(6),
                            icon: Icons.east_rounded,
                            isCode: true,
                            isLast: true,
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 220.ms),

                  if (device.latitude != null && device.longitude != null)
                    const SizedBox(height: 12),

                  // ── Inspection History Card ─────────────
                  _SectionCard(
                    title: 'سجل الفحص',
                    icon: Icons.history_rounded,
                    child: Column(
                      children: [
                        _InfoRow(
                          label: 'آخر فحص',
                          value: _lastInspectionLabel(),
                          icon: Icons.access_time_rounded,
                        ),
                        _InfoRow(
                          label: 'تاريخ آخر فحص',
                          value: _formatDate(device.lastInspectionDate),
                          icon: Icons.calendar_today_rounded,
                        ),
                        _InfoRow(
                          label: 'المفتش الأخير',
                          value: device.lastInspectorName ?? 'غير محدد',
                          icon: Icons.person_rounded,
                          isLast: true,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 250.ms),

                  const SizedBox(height: 24),

                  // ── Start Inspection Button ─────────────
                  _InspectionButton(onTap: onStartInspection)
                      .animate()
                      .fadeIn(delay: 300.ms)
                      .slideY(begin: 0.2),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  STATUS BANNER
// ═══════════════════════════════════════════════════════
class _StatusBanner extends StatelessWidget {
  final Color color, bg;
  final IconData icon;
  final String label, lastInspection;
  final String? inspectorName;

  const _StatusBanner({
    required this.color,
    required this.bg,
    required this.icon,
    required this.label,
    required this.lastInspection,
    this.inspectorName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'الحالة: ',
                      style: AppText.small.copyWith(
                          color: AppColors.textSecondary),
                    ),
                    Text(
                      label,
                      style: AppText.bodyMed.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'آخر فحص: $lastInspection',
                  style: AppText.small,
                ),
                if (inspectorName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'بواسطة: $inspectorName',
                    style: AppText.caption,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  SECTION CARD
// ═══════════════════════════════════════════════════════
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Icon(icon, size: 16, color: AppColors.accent),
                const SizedBox(width: 8),
                Text(title, style: AppText.h4),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.border),
          // Content
          child,
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  INFO ROW
// ═══════════════════════════════════════════════════════
class _InfoRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final bool isLast;
  final bool isCode;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isLast = false,
    this.isCode = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Icon
              Icon(icon, size: 18, color: AppColors.textHint),
              const SizedBox(width: 12),
              // Label
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
              ),
              // Value
              Expanded(
                flex: 3,
                child: Text(
                  value,
                  style: isCode
                      ? TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: valueColor ?? AppColors.accent,
                          letterSpacing: 0.3,
                        )
                      : AppText.bodyMed.copyWith(
                          color: valueColor ?? AppColors.textPrimary,
                        ),
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(
            height: 1,
            color: AppColors.borderLight,
            indent: 46,
          ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════
//  START INSPECTION BUTTON
// ═══════════════════════════════════════════════════════
class _InspectionButton extends StatelessWidget {
  final VoidCallback onTap;
  const _InspectionButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 58,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.accentDark, AppColors.accent, AppColors.accentLight],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.assignment_add,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'بدء الفحص الميداني',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}