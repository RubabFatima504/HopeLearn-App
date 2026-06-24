import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/back_button_circle.dart';
import '../home/home_screen.dart';
import 'create_account_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();

  bool    _isLoading     = false;
  String? _emailError;
  String? _passwordError;
  String? _generalError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Validation ─────────────────────────────────────────────────────────────

  String? _validateEmail(String v) {
    if (v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[\w.-]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(v.trim());
    if (!ok) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String v) {
    if (v.isEmpty) return 'Password is required';
    return null;
  }

  String _authError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'No account found with these credentials';
      case 'wrong-password':
        return 'Incorrect password';
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Login failed. Please try again';
    }
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _onLogin() async {
    final emailErr    = _validateEmail(_emailController.text);
    final passwordErr = _validatePassword(_passwordController.text);
    setState(() {
      _emailError    = emailErr;
      _passwordError = passwordErr;
      _generalError  = null;
    });
    if (emailErr != null || passwordErr != null) return;

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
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
                  l.loginTitle,
                  style: AppTextStyles.screenTitleBold,
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 32.h),

              AppTextField(
                label: l.enterEmailAddress,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                errorText: _emailError,
                onChanged: (_) => setState(() => _emailError = null),
                prefixIcon: Icon(
                  Icons.mail_outline_rounded,
                  color: AppColors.inputIcon,
                  size: 20.r,
                ),
              ),

              SizedBox(height: 20.h),

              AppTextField(
                label: l.enterPasswordField,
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

              SizedBox(height: 8.h),

              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {},
                  child: Text(l.forgotPassword, style: AppTextStyles.linkText),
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
                    border: Border.all(color: const Color(0xFFC0444A).withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    _generalError!,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFFC0444A),
                    ),
                  ),
                ),
              ],

              SizedBox(height: 32.h),

              AppButton(
                label: l.loginBtn,
                onTap: _onLogin,
                isLoading: _isLoading,
              ),

              SizedBox(height: 32.h),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l.newUser, style: AppTextStyles.bodyMedium),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const CreateAccountScreen(),
                        ),
                      ),
                      child: Text(l.createAnAccount, style: AppTextStyles.linkText),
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
