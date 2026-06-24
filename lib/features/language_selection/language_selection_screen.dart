import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../onboarding/onboarding_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen>
    with SingleTickerProviderStateMixin {
  String? _selected; // 'en' or 'ur'
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    if (_selected == null) return;

    final provider = LanguageScope.of(context);
    if (_selected == 'ur') {
      await provider.setUrdu();
    } else {
      await provider.setEnglish();
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeIn,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Same gradient as splash
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF3A6FAA), Color(0xFF2A4E80)],
                ),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: Column(
                  children: [
                    SizedBox(height: 60.h),

                    // App logo / icon
                    Image.asset(
                      AppAssets.splashChildren,
                      height: 200.h,
                      fit: BoxFit.contain,
                    ),

                    SizedBox(height: 40.h),

                    // Title in English
                    Text(
                      'Choose your language',
                      style: GoogleFonts.nunito(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 8.h),

                    // Title in Urdu
                    Text(
                      'اپنی زبان چنیں',
                      style: TextStyle(
                        fontFamily: 'NotoNastaliqUrdu',
                        fontSize: 20.sp,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 48.h),

                    // Language option cards
                    Row(
                      children: [
                        Expanded(
                          child: _LanguageCard(
                            label: 'English',
                            subLabel: 'English',
                            isSelected: _selected == 'en',
                            onTap: () => setState(() => _selected = 'en'),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: _LanguageCard(
                            label: 'اردو',
                            subLabel: 'Urdu',
                            isSelected: _selected == 'ur',
                            isUrdu: true,
                            onTap: () => setState(() => _selected = 'ur'),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Continue button
                    GestureDetector(
                      onTap: _selected != null ? _onContinue : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: double.infinity,
                        height: 56.h,
                        decoration: BoxDecoration(
                          color: _selected != null
                              ? Colors.white
                              : Colors.white30,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _selected == 'ur' ? 'جاری رکھیں' : 'Continue',
                          style: TextStyle(
                            fontFamily:
                                _selected == 'ur' ? 'NotoNastaliqUrdu' : null,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: _selected != null
                                ? AppColors.primary
                                : Colors.white54,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.label,
    required this.subLabel,
    required this.isSelected,
    required this.onTap,
    this.isUrdu = false,
  });

  final String label;
  final String subLabel;
  final bool isSelected;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 110.h,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white30,
            width: isSelected ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
                fontSize: isUrdu ? 26.sp : 22.sp,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.primary : Colors.white,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              subLabel,
              style: TextStyle(
                fontSize: 13.sp,
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.7)
                    : Colors.white60,
              ),
            ),
            if (isSelected) ...[
              SizedBox(height: 8.h),
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 20.r,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
