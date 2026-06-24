import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_button.dart';
import '../questions/question_child_name_screen.dart';

class AccountSuccessScreen extends StatelessWidget {
  const AccountSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          child: Column(
            children: [
              const Spacer(),

              Image.asset(
                AppAssets.accountSuccess,
                height: 240.h,
                fit: BoxFit.contain,
              ),

              SizedBox(height: 28.h),

              Text(
                l.accountSuccessTitle,
                style: AppTextStyles.screenHeading,
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 12.h),

              Text(
                l.accountSuccessSubtitle,
                style: AppTextStyles.bodyLarge,
                textAlign: TextAlign.center,
              ),

              const Spacer(),

              AppButton(
                label: l.letsGo,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const QuestionChildNameScreen(),
                  ),
                ),
              ),

              SizedBox(height: 14.h),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    side: const BorderSide(color: Colors.black, width: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  child: Text(
                    l.goBack,
                    style: GoogleFonts.lexend(
                      fontSize: 15.sp,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}
