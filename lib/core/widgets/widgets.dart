import 'package:access_track/app_localizations.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:flutter/material.dart';


// ═══════════════════════════════════════════════════════
//  STATUS BADGE
// ═══════════════════════════════════════════════════════
class StatusBadge extends StatelessWidget {
  final String label;
  final StatusType type;
  final bool isSmall;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 10,
        vertical: isSmall ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: type.bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: isSmall ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: type.textColor,
        ),
      ),
    );
  }
}

enum StatusType { good, maintenance, review, faulty, pending }

extension StatusTypeExt on StatusType {
  Color get bgColor {
    switch (this) {
      case StatusType.good:        return AppColors.successLight;
      case StatusType.maintenance: return AppColors.maintenanceLight;
      case StatusType.review:      return AppColors.warningLight;
      case StatusType.faulty:      return AppColors.errorLight;
      case StatusType.pending:     return AppColors.infoLight;
    }
  }
  Color get textColor {
    switch (this) {
      case StatusType.good:        return AppColors.success;
      case StatusType.maintenance: return AppColors.maintenance;
      case StatusType.review:      return AppColors.warning;
      case StatusType.faulty:      return AppColors.error;
      case StatusType.pending:     return AppColors.info;
    }
  }
}

StatusType statusFromString(String s) {
  switch (s) {
    case 'good':
      return StatusType.good;
    case 'maintenance':
      return StatusType.maintenance;
    case 'review':
      return StatusType.review;
    case 'faulty':
      return StatusType.faulty;
    case 'minor':
      return StatusType.review;
    default:
      return StatusType.pending;
  }
}

// ═══════════════════════════════════════════════════════
//  STAT CARD
// ═══════════════════════════════════════════════════════
class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;
  final Color iconBg;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.iconColor,
    required this.iconBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 12),
          Text(value, style: AppText.h2),
          const SizedBox(height: 4),
          Text(label, style: AppText.small),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  SECTION HEADER
// ═══════════════════════════════════════════════════════
class SectionHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 8),
        ],
        Expanded(child: Text(title, style: AppText.h4)),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════
//  GRADIENT APP BAR
// ═══════════════════════════════════════════════════════
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool centerTitle;
  final Widget? leading;
  final double height;

  const GradientAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.centerTitle = true,
    this.leading,
    this.height = kToolbarHeight,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: centerTitle,
        leading: leading,
        actions: actions,
        title: subtitle != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppText.h4.copyWith(color: Colors.white)),
                  Text(subtitle!, style: AppText.small.copyWith(color: Colors.white54)),
                ],
              )
            : Text(title, style: AppText.h4.copyWith(color: Colors.white)),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  MINISTRY HEADER CARD (greeting card on home)
// ═══════════════════════════════════════════════════════
class MinistryGreetingCard extends StatelessWidget {
  final String inspectorName;
  final String role;
  final String region;

  const MinistryGreetingCard({
    super.key,
    required this.inspectorName,
    required this.role,
    required this.region,
  });

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'صباح الخير';
    if (h < 17) return 'مساء الخير';
    return 'مساء النور';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting,
                  style: AppText.small.copyWith(color: Colors.white54),
                ),
                const SizedBox(height: 4),
                Text(
                  'm. $inspectorName',
                  style: AppText.h3.copyWith(color: Colors.white, fontSize: 20),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$role — منطقة $region',
                    style: AppText.small.copyWith(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.home_work_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  BOTTOM NAV BAR
// ═══════════════════════════════════════════════════════
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap, required AppLocalizations l,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              _NavItem(icon: Icons.home_rounded,        label: 'الرئيسية', index: 0, current: currentIndex, onTap: onTap),
              _NavItem(icon: Icons.description_rounded, label: 'التقارير', index: 1, current: currentIndex, onTap: onTap),
              _ScanFab(onTap: () => onTap(2)),
              _NavItem(icon: Icons.sync_rounded,        label: 'مزامنة',   index: 3, current: currentIndex, onTap: onTap),
              _NavItem(icon: Icons.person_rounded,      label: 'حسابي',    index: 4, current: currentIndex, onTap: onTap),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int current;
  final Function(int) onTap;

  const _NavItem({required this.icon, required this.label, required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final selected = index == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.accent : AppColors.textHint,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? AppColors.accent : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanFab extends StatelessWidget {
  final VoidCallback onTap;
  const _ScanFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  DEVICE TYPE ICON
// ═══════════════════════════════════════════════════════
class DeviceTypeIcon extends StatelessWidget {
  final String type;
  final double size;
  final Color? bgColor;

  const DeviceTypeIcon({super.key, required this.type, this.size = 40, this.bgColor});

  IconData get _icon {
    switch (type) {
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

  Color get _color {
    switch (type) {
      case 'computer':
      case 'laptop':         return AppColors.info;
      case 'printer':
      case 'scanner':        return AppColors.primary;
      case 'camera':
      case 'access_control': return AppColors.maintenance;
      default:               return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor ?? _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Icon(_icon, color: _color, size: size * 0.5),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  STEP INDICATOR (inspection form)
// ═══════════════════════════════════════════════════════
class StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> labels;

  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final isDone    = i < currentStep;
        final isCurrent = i == currentStep;
        return Expanded(
          child: Row(
            children: [
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 2,
                    color: isDone || isCurrent ? AppColors.accent : AppColors.border,
                  ),
                ),
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColors.success
                          : isCurrent
                              ? AppColors.accent
                              : AppColors.border,
                      shape: BoxShape.circle,
                    ),
                    child: isDone
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : Center(
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isCurrent ? AppColors.primary : AppColors.textSecondary,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labels[i],
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                      color: isCurrent ? AppColors.accent : AppColors.textHint,
                    ),
                  ),
                ],
              ),
              if (i < totalSteps - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    color: isDone ? AppColors.accent : AppColors.border,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  SHIMMER LOADER
// ═══════════════════════════════════════════════════════
class ShimmerCard extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;

  const ShimmerCard({super.key, this.height = 80, this.width, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: AppColors.borderLight,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}