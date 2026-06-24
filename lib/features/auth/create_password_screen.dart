import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/back_button_circle.dart';
import '../account_success/account_success_screen.dart';
import 'login_screen.dart';

class CreatePasswordScreen extends StatefulWidget {
  const CreatePasswordScreen({
    super.key,
    required this.name,
    required this.email,
  });

  final String name;
  final String email;

  @override
  State<CreatePasswordScreen> createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController  = TextEditingController();

  bool    _isLoading      = false;
  String? _passwordError;
  String? _confirmError;
  String? _generalError;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ── Validation ─────────────────────────────────────────────────────────────

  String? _validatePassword(String v) {
    if (v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? _validateConfirm(String v) {
    if (v.isEmpty) return 'Please confirm your password';
    if (v != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  String _authError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters';
      case 'invalid-email':
        return 'Invalid email address';
      default:
        return 'Sign up failed. Please try again';
    }
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _onContinue() async {
    final passErr    = _validatePassword(_passwordController.text);
    final confirmErr = _validateConfirm(_confirmController.text);
    setState(() {
      _passwordError = passErr;
      _confirmError  = confirmErr;
      _generalError  = null;
    });
    if (passErr != null || confirmErr != null) return;

    setState(() => _isLoading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: widget.email,
        password: _passwordController.text,
      );
      await cred.user!.updateDisplayName(widget.name);

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AccountSuccessScreen()),
        (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        _isLoading    = false;
        _generalError = _authError(e.code);
      });
    }
  }

  // ── UI ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              const BackButtonCircle(),
              SizedBox(height: 28.h),

              SizedBox(
                width: double.infinity,
                child: Text(
                  l.createPasswordTitle,
                  style: AppTextStyles.screenTitleBold,
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 8.h),

              // Show which email the account will be created for
              Center(
                child: Text(
                  widget.email,
                  style: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    color: AppColors.textLight,
                  ),
                ),
              ),

              SizedBox(height: 32.h),

              AppTextField(
                label: l.enterPassword,
                controller: _passwordController,
                isPassword: true,
                errorText: _passwordError,
                onChanged: (_) => setState(() => _passwordError = null),
                prefixIcon: Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.inputIcon,
                  size: 20.r,
                ),
              ),

              SizedBox(height: 20.h),

              AppTextField(
                label: l.confirmPassword,
                controller: _confirmController,
                isPassword: true,
                errorText: _confirmError,
                onChanged: (_) => setState(() => _confirmError = null),
                prefixIcon: Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.inputIcon,
                  size: 20.r,
                ),
              ),

              // General Firebase error
              if (_generalError != null) ...[
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDEAEA),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: const Color(0xFFC0444A).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _generalError!,
                    style: TextStyle(fontSize: 12.sp, color: const Color(0xFFC0444A)),
                  ),
                ),
              ],

              SizedBox(height: 36.h),

              AppButton(
                label: l.continueBtn,
                onTap: _onContinue,
                isLoading: _isLoading,
              ),

              SizedBox(height: 32.h),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l.alreadyHaveAccount, style: AppTextStyles.bodyMedium),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      ),
                      child: Text(l.login, style: AppTextStyles.linkText),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }
}
