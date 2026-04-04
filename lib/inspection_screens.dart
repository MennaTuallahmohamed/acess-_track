import 'dart:io';
import 'package:access_track/app_constants.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:access_track/core/modals/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';

import 'package:access_track/core/widgets/widgets.dart';

// ═══════════════════════════════════════════════════════
//  SCREEN 6: INSPECTION FORM (4 steps)
// ═══════════════════════════════════════════════════════
class InspectionFormScreen extends StatefulWidget {
  final DeviceModel device;
  final Future<String?> Function(InspectionDraft draft) onSubmit;
  final VoidCallback onBack;
  /// Prisma `User.id` for audit trail in [InspectionDraft].
  final int? technicianId;

  const InspectionFormScreen({
    super.key,
    required this.device,
    required this.onSubmit,
    required this.onBack,
    this.technicianId,
  });

  @override
  State<InspectionFormScreen> createState() => _InspectionFormScreenState();
}

class _InspectionFormScreenState extends State<InspectionFormScreen> {
  int _step = 2; // 0:Scan done, 1:Details done, 2:Inspection, 3:Send
  InspectionResult? _result;
  final _notesCtrl = TextEditingController();
  final _issueReasonCtrl = TextEditingController();
  File? _photo;
  bool _submitting = false;
  String? _error;
  double? _lat;
  double? _lng;

  static const _stepLabels = ['المسح', 'التفاصيل', 'التفتيش', 'الإرسال'];

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    // In real app: use geolocator
    setState(() { _lat = 30.04; _lng = 31.23; });
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (xfile != null) setState(() => _photo = File(xfile.path));
  }

  bool get _needsIssueReason =>
      _result == InspectionResult.notOk ||
      _result == InspectionResult.partial ||
      _result == InspectionResult.notReachable;

  Future<void> _submit() async {
    if (_result == null) {
      setState(() => _error = 'يرجى تحديد حالة الجهاز');
      return;
    }
    if (_photo == null) {
      setState(() => _error = 'يرجى التقاط صورة للجهاز');
      return;
    }
    if (_needsIssueReason && _issueReasonCtrl.text.trim().isEmpty) {
      setState(() => _error = 'يرجى كتابة سبب المشكلة أو وصف الحالة');
      return;
    }
    setState(() { _submitting = true; _error = null; });

    final draft = InspectionDraft(
      localId: DateTime.now().millisecondsSinceEpoch.toString(),
      deviceId: widget.device.id,
      deviceCode: widget.device.code,
      result: _result!.apiValue,
      notes: _notesCtrl.text.trim(),
      imagePath: _photo?.path,
      latitude: _lat ?? 0,
      longitude: _lng ?? 0,
      createdAt: DateTime.now(),
      inspectorId: widget.technicianId != null
          ? '${widget.technicianId}'
          : 'current_user_id',
      issueReason: _issueReasonCtrl.text.trim(),
    );

    final error = await widget.onSubmit(draft);
    if (mounted) {
      setState(() => _submitting = false);
      if (error != null) setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _issueReasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: widget.onBack,
        ),
        title: Column(
          children: [
            Text(AppStrings.inspectionForm, style: AppText.h4.copyWith(color: Colors.white)),
            Text(widget.device.code, style: AppText.caption.copyWith(color: Colors.white54)),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                // Step indicator
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: StepIndicator(
                    currentStep: _step,
                    totalSteps: 4,
                    labels: _stepLabels,
                  ),
                )
                .animate().fadeIn(duration: 400.ms),

                const SizedBox(height: 16),

                // ─── STEP 3: Inspection ───
                // Device status selector
                _FormSection(
                  title: AppStrings.deviceCondition,
                  child: Column(
                    children: InspectionResult.values.map((r) {
                      final selected = _result == r;
                      return GestureDetector(
                        onTap: () => setState(() { _result = r; _error = null; }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.successLight : AppColors.surfaceGrey,
                            border: Border.all(
                              color: selected ? AppColors.success : AppColors.border,
                              width: selected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: selected ? AppColors.success : Colors.transparent,
                                  border: Border.all(
                                    color: selected ? AppColors.success : AppColors.border,
                                    width: 2,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: selected
                                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                                    : null,
                              ),
                              const SizedBox(width: 14),
                              Text(
                                r.labelAr,
                                style: AppText.body.copyWith(
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                  color: selected ? AppColors.success : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                )
                .animate(delay: 100.ms).fadeIn().slideY(begin: 0.1),

                const SizedBox(height: 12),

                if (_needsIssueReason) ...[
                  _FormSection(
                    title: 'سبب المشكلة / الوصف',
                    child: TextFormField(
                      controller: _issueReasonCtrl,
                      maxLines: 2,
                      textDirection: TextDirection.rtl,
                      decoration: const InputDecoration(
                        hintText: 'وصف مختصر للعطل أو سبب عدم إتمام الفحص',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ).animate(delay: 120.ms).fadeIn().slideY(begin: 0.08),
                  const SizedBox(height: 12),
                ],

                // Notes
                _FormSection(
                  title: AppStrings.notes,
                  child: TextFormField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      hintText: 'الملاحظات — مثال: يعمل بكفاءة، لكن تحتاج شاشته لتنظيف...',
                      alignLabelWithHint: true,
                    ),
                  ),
                )
                .animate(delay: 150.ms).fadeIn().slideY(begin: 0.1),

                const SizedBox(height: 12),

                // Photo
                _FormSection(
                  title: AppStrings.devicePhoto,
                  child: GestureDetector(
                    onTap: _pickPhoto,
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceGrey,
                        border: Border.all(
                          color: _photo != null ? AppColors.accent : AppColors.border,
                          style: BorderStyle.solid,
                          width: _photo != null ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: _photo != null
                          ? Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: Image.file(_photo!, fit: BoxFit.cover, width: double.infinity),
                                ),
                                Positioned(
                                  top: 8, right: 8,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _photo = null),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                                      child: const Icon(Icons.close, color: Colors.white, size: 14),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.add_photo_alternate_rounded, color: AppColors.accent, size: 24),
                                ),
                                const SizedBox(height: 8),
                                Text('اضغط لالتقاط صورة', style: AppText.small),
                              ],
                            ),
                    ),
                  ),
                )
                .animate(delay: 200.ms).fadeIn().slideY(begin: 0.1),

                const SizedBox(height: 12),

                // Location + time
                _FormSection(
                  title: AppStrings.locationTime,
                  child: Row(
                    children: [
                      // Map mini
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EDF2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 32),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _lat != null
                                ? Text('${_lat!.toStringAsFixed(2)}°N ${_lng!.toStringAsFixed(2)}°E', style: AppText.bodyMed)
                                : const Text('جاري تحديد الموقع...', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(
                              '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2,'0')} — ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                              style: AppText.small,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                                const SizedBox(width: 6),
                                Text('GPS نشط', style: AppText.caption.copyWith(color: AppColors.success)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .animate(delay: 250.ms).fadeIn().slideY(begin: 0.1),

                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.errorLight, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error, size: 18),
                        const SizedBox(width: 8),
                        Text(_error!, style: AppText.small.copyWith(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 100),
              ],
            ),
          ),

          // Bottom submit button
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppColors.primary)),
                      )
                    : const Icon(Icons.send_rounded, size: 20),
                label: Text(AppStrings.sendReport),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  final String title;
  final Widget child;
  const _FormSection({required this.title, required this.child});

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
        Text(title, style: AppText.h4),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════
//  SCREEN 7: INSPECTION SUCCESS
// ═══════════════════════════════════════════════════════
class InspectionSuccessScreen extends StatelessWidget {
  final String reportNumber;
  final String deviceName;
  final String result;
  final String inspectorName;
  final double lat;
  final double lng;
  final VoidCallback onScanAnother;
  final VoidCallback onGoHome;

  const InspectionSuccessScreen({
    super.key,
    required this.reportNumber,
    required this.deviceName,
    required this.result,
    required this.inspectorName,
    required this.lat,
    required this.lng,
    required this.onScanAnother,
    required this.onGoHome,
  });

  String get _resultAr {
    switch (result) {
      case 'ok':
      case 'good':
        return 'سليم';
      case 'notOk':
      case 'faulty':
        return 'غير سليم';
      case 'partial':
      case 'minor':
        return 'جزئي';
      case 'notReachable':
      case 'maintenance':
        return 'غير متاح للوصول';
      default:
        return result;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('تم الإرسال بنجاح', style: AppText.h4.copyWith(color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Success icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.successLight,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.success.withOpacity(0.3), width: 3),
              ),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 52),
            )
            .animate()
            .scale(begin: const Offset(0.3, 0.3), curve: Curves.easeOutBack, duration: 600.ms)
            .fadeIn(duration: 300.ms),

            const SizedBox(height: 20),

            Text(
              AppStrings.reportSent,
              style: AppText.h2,
              textAlign: TextAlign.center,
            )
            .animate(delay: 300.ms).fadeIn().slideY(begin: 0.2),

            const SizedBox(height: 8),

            Text(
              AppStrings.reportSavedNote,
              style: AppText.small.copyWith(height: 1.7),
              textAlign: TextAlign.center,
            )
            .animate(delay: 400.ms).fadeIn(),

            const SizedBox(height: 32),

            // Report summary
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.description_rounded, size: 20, color: AppColors.accent),
                      const SizedBox(width: 10),
                      Text(AppStrings.reportSummary, style: AppText.h4),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 16),
                  _SummaryRow(AppStrings.reportNumber, reportNumber, isCode: true),
                  _SummaryRow(AppStrings.device, deviceName),
                  _SummaryRow(AppStrings.status, _resultAr, isStatus: true, statusValue: result),
                  _SummaryRow(AppStrings.inspector, inspectorName),
                  _SummaryRow(
                    AppStrings.coordinates,
                    '${lat.toStringAsFixed(2)}°N ${lng.toStringAsFixed(2)}°E',
                    isCode: true,
                  ),
                ],
              ),
            )
            .animate(delay: 500.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2),

            const SizedBox(height: 32),

            // Buttons
            ElevatedButton.icon(
              onPressed: onScanAnother,
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
              label: Text(AppStrings.scanAnother),
            )
            .animate(delay: 650.ms).fadeIn().slideY(begin: 0.2),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: onGoHome,
              child: Text(AppStrings.backHome),
            )
            .animate(delay: 700.ms).fadeIn(),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isCode;
  final bool isStatus;
  final String? statusValue;

  const _SummaryRow(this.label, this.value, {
    this.isCode = false,
    this.isStatus = false,
    this.statusValue,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Text(label, style: AppText.small),
        const Spacer(),
        if (isStatus && statusValue != null)
          StatusBadge(label: value, type: statusFromString(statusValue!))
        else
          Text(
            value,
            style: isCode
                ? TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  )
                : AppText.bodyMed,
          ),
      ],
    ),
  );
}

