import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/question_header.dart';
import '../selected_buddy/selected_buddy_screen.dart';

class BuddyModel {
  const BuddyModel({
    required this.name,
    required this.image,
    required this.description,
  });
  final String name;
  final String image;
  final String description;
}

const List<BuddyModel> kBuddies = [
  BuddyModel(
    name: 'Bloop',
    image: AppAssets.buddy1,
    description: 'Bloop loves asking questions and discovering how things work.',
  ),
  BuddyModel(
    name: 'Ziggy',
    image: AppAssets.buddy2,
    description: 'Ziggy is full of energy and makes every lesson an adventure.',
  ),
  BuddyModel(
    name: 'Mochi',
    image: AppAssets.buddy3,
    description: 'Mochi is calm and caring — always ready to listen and help.',
  ),
  BuddyModel(
    name: 'Rizbot',
    image: AppAssets.buddy4,
    description: 'Rizbot loves logic puzzles and finding smart solutions.',
  ),
  BuddyModel(
    name: 'Sunny',
    image: AppAssets.buddy5,
    description: 'Sunny brings warmth and joy to every learning moment.',
  ),
];

class SelectBuddyScreen extends StatefulWidget {
  const SelectBuddyScreen({
    super.key,
    required this.childName,
    required this.childAge,
  });
  final String childName;
  final int childAge;

  @override
  State<SelectBuddyScreen> createState() => _SelectBuddyScreenState();
}

class _SelectBuddyScreenState extends State<SelectBuddyScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _currentIndex,
      viewportFraction: 0.75,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= kBuddies.length) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onContinue() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SelectedBuddyScreen(
          buddy: kBuddies[_currentIndex],
          childName: widget.childName,
          childAge: widget.childAge,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  QuestionHeader(current: 3, total: 6),
                  SizedBox(height: 32.h),
                  Text(
                    AppStrings.selectBuddyTitle,
                    style: AppTextStyles.questionHeading,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppStrings.selectBuddySubtitle,
                    style: AppTextStyles.bodyLarge,
                  ),
                ],
              ),
            ),

            SizedBox(height: 32.h),

            // Buddy carousel
            SizedBox(
              height: 260.h,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: kBuddies.length,
                    onPageChanged: (i) => setState(() => _currentIndex = i),
                    itemBuilder: (_, i) {
                      final isActive = i == _currentIndex;
                      return AnimatedScale(
                        scale: isActive ? 1.0 : 0.80,
                        duration: const Duration(milliseconds: 300),
                        child: Image.asset(
                          kBuddies[i].image,
                          fit: BoxFit.contain,
                        ),
                      );
                    },
                  ),

                  // Left arrow
                  if (_currentIndex > 0)
                    Positioned(
                      left: 12.w,
                      child: _NavArrow(
                        icon: Icons.arrow_back_ios_rounded,
                        onTap: () => _goTo(_currentIndex - 1),
                      ),
                    ),

                  // Right arrow
                  if (_currentIndex < kBuddies.length - 1)
                    Positioned(
                      right: 12.w,
                      child: _NavArrow(
                        icon: Icons.arrow_forward_ios_rounded,
                        onTap: () => _goTo(_currentIndex + 1),
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(height: 12.h),

            Text(
              'Meet ${kBuddies[_currentIndex].name}',
              style: AppTextStyles.buddyName,
            ),

            const Spacer(),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: AppButton(
                label: AppStrings.continueBtn,
                onTap: _onContinue,
              ),
            ),

            SizedBox(height: 28.h),
          ],
        ),
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(
          color: AppColors.scaffoldBg,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 16.r, color: AppColors.textMedium),
      ),
    );
  }
}
