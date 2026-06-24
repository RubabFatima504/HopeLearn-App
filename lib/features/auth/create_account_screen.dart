import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/back_button_circle.dart';
import 'create_password_screen.dart';
import 'login_screen.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _nameController  = TextEditingController();
  final _emailController = TextEditingController();

  String? _nameError;
  String? _emailError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // ── Validation ─────────────────────────────────────────────────────────────

  String? _validateName(String v) {
    if (v.trim().isEmpty) return 'Full name is required';
    return null;
  }

  String? _validateEmail(String v) {
    if (v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[\w.-]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(v.trim());
    if (!ok) return 'Enter a valid email address';
    return null;
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  void _onContinue() {
    final nameErr  = _validateName(_nameController.text);
    final emailErr = _validateEmail(_emailController.text);
    setState(() {
      _nameError  = nameErr;
      _emailError = emailErr;
    });
    if (nameErr != null || emailErr != null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreatePasswordScreen(
          name:  _nameController.text.trim(),
          email: _emailController.text.trim(),
        ),
      ),
    );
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
                  l.createAccountTitle,
                  style: AppTextStyles.screenTitleBold,
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 32.h),

              AppTextField(
                label: l.enterFullName,
                controller: _nameController,
                keyboardType: TextInputType.name,
                errorText: _nameError,
                onChanged: (_) => setState(() => _nameError = null),
              ),

              SizedBox(height: 20.h),

              AppTextField(
                label: l.enterEmail,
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

              SizedBox(height: 32.h),

              AppButton(label: l.continueBtn, onTap: _onContinue),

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
