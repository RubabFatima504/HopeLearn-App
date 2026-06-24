import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/question_header.dart';
import 'select_buddy_screen.dart';

class QuestionChildAgeScreen extends StatefulWidget {
  const QuestionChildAgeScreen({super.key, required this.childName});
  final String childName;

  @override
  State<QuestionChildAgeScreen> createState() => _QuestionChildAgeScreenState();
}

class _QuestionChildAgeScreenState extends State<QuestionChildAgeScreen> {
  int? _selectedAge;
  final List<int> _ages = List.generate(17, (i) => i + 2);

  void _onContinue() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SelectBuddyScreen(
          childName: widget.childName,
          childAge: _selectedAge ?? 0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              QuestionHeader(current: 2, total: 6),
              SizedBox(height: 32.h),

              Text(l.questionChildAgeTitle, style: AppTextStyles.questionHeading),
              SizedBox(height: 8.h),
              Text(l.questionChildAgeSubtitle, style: AppTextStyles.bodyLarge),

              SizedBox(height: 32.h),

              GestureDetector(
                onTap: _showAgePicker,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.inputBorder),
                    borderRadius: BorderRadius.circular(12.r),
                    color: AppColors.inputFill,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedAge != null
                            ? '$_selectedAge years'
                            : l.enterAge,
                        style: AppTextStyles.inputText.copyWith(
                          color: _selectedAge != null
                              ? AppColors.textDark
                              : AppColors.inputIcon,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textMedium,
                        size: 22.r,
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              AppButton(label: l.continueBtn, onTap: _onContinue),
              SizedBox(height: 28.h),
            ],
          ),
        ),
      ),
    );
  }

  void _showAgePicker() {
    showModalBottomSheet<void>(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => SizedBox(
        height: 300.h,
        child: Column(
          children: [
            SizedBox(height: 12.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: ListView.builder(
                itemCount: _ages.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(
                    '${_ages[i]} years',
                    style: AppTextStyles.inputText,
                  ),
                  onTap: () {
                    setState(() => _selectedAge = _ages[i]);
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
