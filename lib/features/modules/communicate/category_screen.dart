import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'practice_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String selectedLanguage = 'en';

  final List<Map<String, dynamic>> categories = [
    {
      'title_en': 'Animals',
      'title_ur': 'جانور',
      'subtitle_en': '22 items',
      'subtitle_ur': '22 آئٹمز',
      'emoji': '🐱',
      'image': 'animals.png',
      'color': const Color(0xFF9C27B0),
    },
    {
      'title_en': 'Emotions',
      'title_ur': 'جذبات',
      'subtitle_en': '18 items',
      'subtitle_ur': '18 آئٹمز',
      'emoji': '😊',
      'image': 'emotions.png',
      'color': const Color(0xFF74BD76),
    },
    {
      'title_en': 'Daily Needs',
      'title_ur': 'روزمرہ',
      'subtitle_en': '55 items',
      'subtitle_ur': '55 آئٹمز',
      'emoji': '🍎',
      'image': 'daily_needs.png',
      'color': const Color(0xFFBF8F47),
    },
    {
      'title_en': 'Body Parts',
      'title_ur': 'جسم',
      'subtitle_en': '16 items',
      'subtitle_ur': '16 آئٹمز',
      'emoji': '👁️',
      'image': 'body_parts.png',
      'color': const Color(0xFF2196F3),
    },
    {
      'title_en': 'Colors',
      'title_ur': 'رنگ',
      'subtitle_en': '14 items',
      'subtitle_ur': '14 آئٹمز',
      'emoji': '🎨',
      'image': 'colors.png',
      'color': const Color(0xFFE91E63),
    },
    {
      'title_en': 'Home & Family',
      'title_ur': 'گھر اور خاندان',
      'subtitle_en': '24 items',
      'subtitle_ur': '24 آئٹمز',
      'emoji': '🏠',
      'image': 'home_family.png',
      'color': const Color(0xFF795548),
    },
    {
      'title_en': 'School',
      'title_ur': 'اسکول',
      'subtitle_en': '27 items',
      'subtitle_ur': '27 آئٹمز',
      'emoji': '🏫',
      'image': 'school.png',
      'color': const Color(0xFF3F51B5),
    },
    {
      'title_en': 'Hygiene',
      'title_ur': 'صفائی',
      'subtitle_en': '19 items',
      'subtitle_ur': '19 آئٹمز',
      'emoji': '🧼',
      'image': 'hygiene.png',
      'color': const Color(0xFF00BCD4),
    },
    {
      'title_en': 'Play',
      'title_ur': 'کھیل',
      'subtitle_en': '30 items',
      'subtitle_ur': '30 آئٹمز',
      'emoji': '⚽',
      'image': 'play.png',
      'color': const Color(0xFFFF5722),
    },
    {
      'title_en': 'Requests',
      'title_ur': 'درخواستیں',
      'subtitle_en': '16 items',
      'subtitle_ur': '16 آئٹمز',
      'emoji': '🙏',
      'image': 'requests.png',
      'color': const Color(0xFF9C27B0),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF87CEEB),
                  Color(0xFFB8E4FF),
                  Color(0xFFEAEFF2),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: 16.w,
                    right: 16.w,
                    top: 22.h,
                    bottom: 12.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4DBBCE),
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.arrow_back_ios_rounded,
                                color: Colors.white,
                                size: 16.r,
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                selectedLanguage == 'en' ? 'Back' : 'واپس',
                                style: GoogleFonts.cherryBombOne(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4DBBCE),
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _langButton('EN', 'en'),
                            Container(
                              width: 1.w,
                              height: 20.h,
                              color: Colors.white.withAlpha(100),
                            ),
                            _langButton('اردو', 'ur'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 12.w,
                      right: 12.w,
                      top: 18.h,
                      bottom: 28.h,
                    ),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => SizedBox(width: 14.w),
                      itemBuilder: (context, index) {
                        return AspectRatio(
                          aspectRatio: 0.90,
                          child: _CategoryCard(
                            category: categories[index],
                            language: selectedLanguage,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _langButton(String label, String lang) {
    final bool isSelected = selectedLanguage == lang;
    return GestureDetector(
      onTap: () => setState(() => selectedLanguage = lang),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withAlpha(50) : Colors.transparent,
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Text(
          label,
          style: GoogleFonts.cherryBombOne(
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : Colors.white.withAlpha(180),
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.language});

  final Map<String, dynamic> category;
  final String language;

  String get displayTitle => language == 'en'
      ? category['title_en'] as String
      : category['title_ur'] as String;
  String get displaySubtitle => language == 'en'
      ? category['subtitle_en'] as String
      : category['subtitle_ur'] as String;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                PracticeScreen(category: category, language: language),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: category['color'] as Color,
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: Padding(
                padding: EdgeInsets.fromLTRB(10.w, 12.h, 10.w, 8.h),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Image.asset(
                    'assets/images/categories/${category['image']}',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(30),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Center(
                          child: Text(
                            category['emoji'],
                            style: TextStyle(fontSize: 50.sp),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 0, 12.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayTitle,
                    style: GoogleFonts.cherryBombOne(
                      fontSize: 12.sp,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    displaySubtitle,
                    style: GoogleFonts.lexend(
                      fontSize: 10.sp,
                      color: Colors.white.withAlpha(230),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
