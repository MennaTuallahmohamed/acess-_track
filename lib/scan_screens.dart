import 'package:access_track/app_constants.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:access_track/core/modals/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/widgets/widgets.dart';

// ═══════════════════════════════════════════════════════
//  SCREEN 4: SCAN BARCODE
// ═══════════════════════════════════════════════════════
class ScanBarcodeScreen extends StatefulWidget {
  final Function(String code) onBarcodeScanned;
  final Function(String code) onManualSearch;
  final List<String> recentScans;

  const ScanBarcodeScreen({
    super.key,
    required this.onBarcodeScanned,
    required this.onManualSearch,
    required this.recentScans,
  });

  @override
  State<ScanBarcodeScreen> createState() => _ScanBarcodeScreenState();
}

class _ScanBarcodeScreenState extends State<ScanBarcodeScreen> {
  final MobileScannerController _scanner = MobileScannerController();
  final _manualCtrl = TextEditingController();
  bool _scanned = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _scanner.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code != null && code.isNotEmpty) {
      setState(() => _scanned = true);
      _scanner.stop();
      widget.onBarcodeScanned(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('مسح الباركود', style: AppText.h4.copyWith(color: Colors.white)),
        actions: [
          IconButton(
            icon: Icon(
              _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _torchOn ? AppColors.accent : Colors.white54,
              size: 24,
            ),
            onPressed: () {
              _scanner.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Camera viewport
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                // Camera feed
                MobileScanner(
                  controller: _scanner,
                  onDetect: _onDetect,
                ),

                // Scan overlay
                _ScanOverlay(),

                // GPS indicator
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'GPS نشط — القاهرة، مصر',
                            style: AppText.small.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom panel — FIXED OVERFLOW
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: const BoxDecoration(
                color: AppColors.surfaceGrey,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Divider label
                    Row(
                      children: [
                        const Expanded(child: Divider(color: AppColors.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text('أو', style: AppText.small),
                        ),
                        const Expanded(child: Divider(color: AppColors.border)),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Manual input label
                    Text('إدخال يدوي', style: AppText.bodyMed, textAlign: TextAlign.right),
                    const SizedBox(height: 8),

                    // Input + Button Row
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _manualCtrl,
                            textDirection: TextDirection.ltr,
                            textCapitalization: TextCapitalization.characters,
                            maxLines: 1,
                            decoration: InputDecoration(
                              hintText: 'EGY-CAI-XXXX',
                              prefixIcon: const Icon(Icons.qr_code_rounded, size: 20, color: AppColors.textHint),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 20),
                            onPressed: () {
                              if (_manualCtrl.text.trim().isNotEmpty) {
                                widget.onManualSearch(_manualCtrl.text.trim().toUpperCase());
                              }
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Search DB button
                    SizedBox(
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          if (_manualCtrl.text.trim().isNotEmpty) {
                            widget.onManualSearch(_manualCtrl.text.trim().toUpperCase());
                          }
                        },
                        icon: const Icon(Icons.search_rounded, size: 18),
                        label: Text('بحث في قاعدة البيانات'),
                      ),
                    ),

                    if (widget.recentScans.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ..._buildRecentScans(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRecentScans() {
    return widget.recentScans.take(1).map((s) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: _RecentScanChip(code: s, onTap: () => widget.onManualSearch(s)),
    )).toList();
  }
}

class _ScanOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Dark overlay
        ColoredBox(
          color: Colors.black.withOpacity(0.5),
          child: const SizedBox.expand(),
        ),
        // Clear viewport rectangle
        Center(
          child: Container(
            width: 260,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(color: AppColors.accent, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                // Corner indicators
                ..._corners(),
                // Scan line animation
                _ScanLine(),
              ],
            ),
          ),
        ),
        // Instruction text
        Positioned(
          bottom: 80,
          left: 0, right: 0,
          child: Text(
            'وجّه الكاميرا نحو الباركود',
            textAlign: TextAlign.center,
            style: AppText.small.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }

  List<Widget> _corners() {
    const size = 20.0;
    const w = 3.0;
    const c = AppColors.accent;
    return [
      _Corner(top: 0, left: 0,   borderTop: w, borderLeft: w,   color: c, size: size),
      _Corner(top: 0, right: 0,  borderTop: w, borderRight: w,  color: c, size: size),
      _Corner(bottom: 0, left: 0,  borderBottom: w, borderLeft: w,  color: c, size: size),
      _Corner(bottom: 0, right: 0, borderBottom: w, borderRight: w, color: c, size: size),
    ];
  }
}

class _Corner extends StatelessWidget {
  final double? top, left, right, bottom;
  final double borderTop, borderLeft, borderRight, borderBottom, size;
  final Color color;

  const _Corner({
    this.top, this.left, this.right, this.bottom,
    this.borderTop = 0, this.borderLeft = 0, this.borderRight = 0, this.borderBottom = 0,
    required this.color, required this.size,
  });

  @override
  Widget build(BuildContext context) => Positioned(
    top: top, left: left, right: right, bottom: bottom,
    child: Container(
      width: size, height: size,
      decoration: BoxDecoration(
        border: Border(
          top:    borderTop    > 0 ? BorderSide(color: color, width: borderTop)    : BorderSide.none,
          left:   borderLeft   > 0 ? BorderSide(color: color, width: borderLeft)   : BorderSide.none,
          right:  borderRight  > 0 ? BorderSide(color: color, width: borderRight)  : BorderSide.none,
          bottom: borderBottom > 0 ? BorderSide(color: color, width: borderBottom) : BorderSide.none,
        ),
      ),
    ),
  );
}

class _ScanLine extends StatefulWidget {
  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
    _anim = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _ctrl.repeat(reverse: true);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, __) => Positioned(
      left: 8, right: 8,
      top: 8 + _anim.value * 168,
      child: Container(
        height: 2,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.transparent, AppColors.accent, Colors.transparent],
          ),
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    ),
  );
}

class _RecentScanChip extends StatelessWidget {
  final String code;
  final VoidCallback onTap;
  const _RecentScanChip({required this.code, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border)
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.history_rounded, size: 14, color: AppColors.textHint),
          const SizedBox(width: 6),
          Text('آخر مسح: $code', style: AppText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════
//  SCREEN 5: DEVICE DETAILS
// ═══════════════════════════════════════════════════════
class DeviceDetailsScreen extends StatelessWidget {
  final DeviceModel device;
  final VoidCallback onStartInspection;
  final VoidCallback onBack;

  const DeviceDetailsScreen({
    super.key,
    required this.device,
    required this.onStartInspection,
    required this.onBack,
  });

  String _formatDate(DateTime? d) {
    if (d == null) return 'لا يوجد';
    const months = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    return '${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Header
              SliverAppBar(
                expandedHeight: 0,
                backgroundColor: AppColors.primary,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                  onPressed: onBack,
                ),
                title: Text('تفاصيل الجهاز', style: AppText.h4.copyWith(color: Colors.white)),
                centerTitle: true,
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [

                      // Device card header
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            // Code
                            Text(
                              device.code,
                              style: AppText.caption.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                DeviceTypeIcon(type: device.type, size: 52),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(device.name, style: AppText.h4),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          StatusBadge(
                                            label: device.statusAr,
                                            type: statusFromString(device.status),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: AppColors.surfaceGrey,
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Text(device.brand, style: AppText.small.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                      .animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),

                      const SizedBox(height: 16),

                      // Device data
                      _InfoSection(
                        title: 'بيانات الجهاز',
                        icon: Icons.info_outline_rounded,
                        rows: [
                          _InfoRow('نوع الجهاز', device.typeAr),
                          _InfoRow('الموقع', '${device.room} — ${device.building}'),
                        ],
                      )
                      .animate(delay: 100.ms).fadeIn().slideY(begin: 0.1),

                      const SizedBox(height: 12),

                      // Maintenance status
                      _InfoSection(
                        title: 'حالة الصيانة',
                        icon: Icons.build_circle_outlined,
                        rows: [
                          _InfoRow('آخر تفتيش', _formatDate(device.lastInspectionDate)),
                          _InfoRow('المفتش', device.lastInspectorName ?? 'لا يوجد'),
                        ],
                      )
                      .animate(delay: 150.ms).fadeIn().slideY(begin: 0.1),

                      const SizedBox(height: 12),

                      // Location map placeholder
                      _MapPlaceholder(
                        building: device.building,
                        lat: device.latitude,
                        lng: device.longitude,
                      )
                      .animate(delay: 200.ms).fadeIn(),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Start inspection button
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onStartInspection,
                  icon: const Icon(Icons.search_rounded, size: 20),
                  label: const Text('ابدأ التفتيش'),
                ),
              ),
            ),
          )
          .animate(delay: 250.ms).fadeIn().slideY(begin: 0.3, curve: Curves.easeOut),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_InfoRow> rows;

  const _InfoSection({required this.title, required this.icon, required this.rows});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(title, style: AppText.h4),
          ],
        ),
        const SizedBox(height: 14),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 14),
        ...rows.asMap().entries.map((e) => Padding(
          padding: EdgeInsets.only(bottom: e.key < rows.length - 1 ? 12 : 0),
          child: Row(
            children: [
              Text(e.value.label, style: AppText.small),
              const Spacer(),
              Text(e.value.value, style: AppText.bodyMed, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        )),
      ],
    ),
  );
}

class _InfoRow {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);
}

class _MapPlaceholder extends StatelessWidget {
  final String building;
  final double? lat;
  final double? lng;
  const _MapPlaceholder({required this.building, this.lat, this.lng});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 18, color: AppColors.accent),
              const SizedBox(width: 8),
              Text('موقع الجهاز', style: AppText.h4),
            ],
          ),
        ),
        // Map placeholder
        Container(
          height: 140,
          decoration: BoxDecoration(
            color: const Color(0xFFE8EDF2),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Stack(
            children: [
              // Grid pattern
              CustomPaint(painter: _MapGridPainter(), child: const SizedBox.expand()),
              // Location pin
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(building, style: AppText.small.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Container(
                      width: 2, height: 10,
                      color: AppColors.primary,
                    ),
                    Container(
                      width: 12, height: 12,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.15)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}