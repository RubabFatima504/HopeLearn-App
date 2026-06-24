import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_button.dart';
import 'create_account_screen.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 60.h),

              Image.asset(
                AppAssets.welcomeChild,
                width: double.infinity,
                height: 290.h,
                fit: BoxFit.contain,
                alignment: Alignment.center,
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 18.h),

                    Text(
                      l.welcomeTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.screenHeading,
                    ),

                    SizedBox(height: 10.h),

                    Text(
                      l.welcomeSubtitle,
                      textAlign: TextAlign.start,
                      style: AppTextStyles.bodyLarge,
                    ),

                    SizedBox(height: 120.h),

                    _PrivacyText(),

                    SizedBox(height: 16.h),

                    AppButton(
                      label: l.createAccount,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CreateAccountScreen(),
                        ),
                      ),
                    ),

                    SizedBox(height: 14.h),

                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        side: const BorderSide(color: Colors.black, width: 1.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.lexend(
                            fontSize: 15.sp,
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w500,
                          ),
                          children: [
                            TextSpan(text: l.alreadyHaveAccount),
                            TextSpan(
                              text: l.login,
                              style: GoogleFonts.lexend(
                                fontSize: 15.sp,
                                color: AppColors.linkColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 28.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return RichText(
      text: TextSpan(
        style: GoogleFonts.lexend(fontSize: 12.sp, color: AppColors.textLight),
        children: [
          TextSpan(text: l.privacyTermsPrefix),
          TextSpan(
            text: l.privacyTermsLink,
            style: GoogleFonts.lexend(
              fontSize: 12.sp,
              color: AppColors.linkColor,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.linkColor,
            ),
          ),
        ],
      ),
    );
  }
}
