import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Header used on all question / onboarding-flow screens.
/// Shows a back button, "Question X/Y" label and a progress bar.
class QuestionHeader extends StatelessWidget {
  const QuestionHeader({
    super.key,
    required this.current,
    required this.total,
    this.onBack,
  });

  final int current;
  final int total;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final progress = current / total;

    return Row(
      children: [
        GestureDetector(
          onTap: onBack ?? () => Navigator.maybePop(context),
          child: Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.arrow_back,
              color: AppColors.primary,
              size: 18.r,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question $current/$total',
                style: AppTextStyles.progressLabel,
              ),
              SizedBox(height: 4.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.progressTrack,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.progressFill,
                  ),
                  minHeight: 8.h,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
