import 'package:access_track/app_constants.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';


// ═══════════════════════════════════════════════════════
//  SCREEN 1: SPLASH
// ═══════════════════════════════════════════════════════
class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _ctrl.addListener(() => setState(() => _progress = _ctrl.value));
    _ctrl.forward().then((_) => widget.onFinished());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryDark, AppColors.primaryLight],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // Logo
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.account_balance_rounded,
                  size: 52,
                  color: AppColors.primary,
                ),
              )
              .animate()
              .fadeIn(duration: 600.ms)
              .scale(begin: const Offset(0.7, 0.7), curve: Curves.easeOutBack),

              const SizedBox(height: 28),

              // Ministry name
              Text(
                AppStrings.ministry,
                style: AppText.h2.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              )
              .animate(delay: 400.ms)
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.3, curve: Curves.easeOut),

              const SizedBox(height: 8),

              Text(
                AppStrings.republic,
                style: AppText.body.copyWith(color: Colors.white54),
              )
              .animate(delay: 500.ms)
              .fadeIn(duration: 500.ms),

              const SizedBox(height: 20),

              // Egypt flag colors bar
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _FlagStripe(color: const Color(0xFFCE1126), width: 40),
                  _FlagStripe(color: Colors.white.withOpacity(0.8), width: 40),
                  _FlagStripe(color: const Color(0xFF1A1A1A), width: 40),
                ],
              )
              .animate(delay: 600.ms)
              .fadeIn(duration: 400.ms),

              const SizedBox(height: 32),

              Text(
                AppStrings.appName,
                style: AppText.body.copyWith(color: Colors.white70),
              )
              .animate(delay: 700.ms)
              .fadeIn(duration: 500.ms),

              const Spacer(flex: 2),

              // Progress bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _progress,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                        minHeight: 4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.version,
                      style: AppText.caption.copyWith(color: Colors.white38),
                    ),
                  ],
                ),
              )
              .animate(delay: 800.ms)
              .fadeIn(duration: 600.ms),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlagStripe extends StatelessWidget {
  final Color color;
  final double width;
  const _FlagStripe({required this.color, required this.width});

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 6,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(3),
    ),
    margin: const EdgeInsets.symmetric(horizontal: 2),
  );
}

// ═══════════════════════════════════════════════════════
//  SCREEN 2: LOGIN
// ═══════════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  final Future<bool> Function(String employeeId, String password) onLogin;

  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _empCtrl  = TextEditingController(text: '');
  final _passCtrl = TextEditingController(text: '');
  final _formKey  = GlobalKey<FormState>();

  bool _obscure    = true;
  bool _remember   = false;
  bool _loading    = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    final ok = await widget.onLogin(_empCtrl.text.trim(), _passCtrl.text);
    if (mounted) {
      setState(() => _loading = false);
      if (!ok) setState(() => _error = 'الرقم الوظيفي أو كلمة المرور غير صحيحة');
    }
  }

  @override
  void dispose() {
    _empCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primaryLight],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // White card bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.68,
              decoration: BoxDecoration(
                color: AppColors.surfaceGrey,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Header
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 6))],
                    ),
                    child: const Icon(Icons.account_balance_rounded, size: 36, color: AppColors.primary),
                  )
                  .animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.8, 0.8)),

                  const SizedBox(height: 16),

                  Text(AppStrings.appName, style: AppText.h3.copyWith(color: Colors.white))
                  .animate(delay: 150.ms).fadeIn().slideY(begin: 0.3),

                  Text(AppStrings.forAuth, style: AppText.small.copyWith(color: Colors.white60))
                  .animate(delay: 200.ms).fadeIn(),

                  const SizedBox(height: 32),

                  // Form card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 4))],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Employee ID
                          _FieldLabel(AppStrings.employeeId),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _empCtrl,
                            textDirection: TextDirection.ltr,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '12045',
                              prefixIcon: const Icon(Icons.badge_rounded, color: AppColors.textHint, size: 20),
                            ),
                            validator: (v) => (v == null || v.isEmpty) ? 'أدخل الرقم الوظيفي' : null,
                          ),

                          const SizedBox(height: 20),

                          // Password
                          _FieldLabel(AppStrings.password),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _passCtrl,
                            obscureText: _obscure,
                            textDirection: TextDirection.ltr,
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.textHint, size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  color: AppColors.textHint,
                                  size: 20,
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 6) ? 'كلمة المرور قصيرة جداً' : null,
                          ),

                          const SizedBox(height: 16),

                          // Remember + Forgot
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => setState(() => _remember = !_remember),
                                child: Row(
                                  children: [
                                    Checkbox(value: _remember, onChanged: (v) => setState(() => _remember = v!)),
                                    Text(AppStrings.rememberMe, style: AppText.small),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  minimumSize: Size.zero,
                                  padding: EdgeInsets.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(AppStrings.forgotPass, style: AppText.small.copyWith(color: AppColors.accent, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),

                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.errorLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline, color: AppColors.error, size: 18),
                                  const SizedBox(width: 8),
                                  Text(_error!, style: AppText.small.copyWith(color: AppColors.error)),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 24),

                          // Login button
                          ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            child: _loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation(AppColors.primary),
                                    ),
                                  )
                                : Text(AppStrings.login),
                          ),
                        ],
                      ),
                    ),
                  )
                  .animate(delay: 300.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.2, curve: Curves.easeOut),

                  const SizedBox(height: 24),

                  // SSL note
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline, size: 14, color: Colors.white54),
                      const SizedBox(width: 6),
                      Text(AppStrings.sslNote, style: AppText.caption.copyWith(color: Colors.white54)),
                    ],
                  )
                  .animate(delay: 500.ms).fadeIn(),

                  const SizedBox(height: 8),
                  Text(
                    '${AppStrings.version} — ${AppStrings.ministry}',
                    style: AppText.caption.copyWith(color: Colors.white38),
                  )
                  .animate(delay: 550.ms).fadeIn(),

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

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppText.bodyMed,
    textAlign: TextAlign.right,
  );
}