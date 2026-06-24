import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/question_header.dart';
import 'question_child_age_screen.dart';

class QuestionChildNameScreen extends StatefulWidget {
  const QuestionChildNameScreen({super.key});


  @override
  State<QuestionChildNameScreen> createState() =>
      _QuestionChildNameScreenState();
}

class _QuestionChildNameScreenState extends State<QuestionChildNameScreen> {
  final _nameController     = TextEditingController();
  final _nicknameController = TextEditingController();
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  void _onContinue() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Please enter the child\'s name');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuestionChildAgeScreen(childName: name),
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
              QuestionHeader(current: 1, total: 6),
              SizedBox(height: 32.h),

              Text(l.questionChildNameTitle, style: AppTextStyles.questionHeading),
              SizedBox(height: 8.h),
              Text(l.questionChildNameSubtitle, style: AppTextStyles.bodyLarge),

              SizedBox(height: 32.h),

              AppTextField(
                label: l.fullName,
                controller: _nameController,
                keyboardType: TextInputType.name,
                errorText: _nameError,
                onChanged: (_) => setState(() => _nameError = null),
              ),

              SizedBox(height: 18.h),

              AppTextField(
                label: l.nickname,
                controller: _nicknameController,
                keyboardType: TextInputType.name,
              ),

              SizedBox(height: 6.h),
              Text(
                l.optional,
                style: AppTextStyles.linkText.copyWith(
                  decoration: TextDecoration.none,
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
}
