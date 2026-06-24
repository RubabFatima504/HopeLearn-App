import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hopelearn/core/services/firestore_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/back_button_circle.dart';
import '../home/home_screen.dart';
import '../questions/select_buddy_screen.dart';

class SelectedBuddyScreen extends StatefulWidget {
  const SelectedBuddyScreen({
    super.key,
    required this.buddy,
    required this.childName,
    required this.childAge,
  });

  final BuddyModel buddy;
  final String childName;
  final int childAge;

  @override
  State<SelectedBuddyScreen> createState() => _SelectedBuddyScreenState();
}

class _SelectedBuddyScreenState extends State<SelectedBuddyScreen> {
  bool _isLoading = false;

  Future<void> _onContinue() async {
    setState(() => _isLoading = true);
    await FirestoreService.saveChildProfile(
      name: widget.childName,
      age: widget.childAge,
      buddy: widget.buddy.name,
    );
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 20.h),
              Align(
                alignment: Alignment.centerLeft,
                child: BackButtonCircle(),
              ),
              SizedBox(height: 28.h),

              Text(
                'Learning buddy is ${widget.buddy.name}',
                style: AppTextStyles.questionHeading,
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 10.h),

              Text(
                widget.buddy.description,
                style: AppTextStyles.bodyLarge,
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 32.h),

              Expanded(
                child: Image.asset(widget.buddy.image, fit: BoxFit.contain),
              ),

              SizedBox(height: 24.h),

              AppButton(
                label: l.continueBtn,
                onTap: _onContinue,
                isLoading: _isLoading,
              ),

              SizedBox(height: 12.h),

              Text(
                l.selectedBuddyNote,
                style: AppTextStyles.captionText,
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 28.h),
            ],
          ),
        ),
      ),
    );
  }
}
