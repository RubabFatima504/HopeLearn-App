import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/localization/app_localizations.dart';
import 'games/learn_emotions/learn_emotions_screen.dart';
import 'games/match_emotions/match_emotions_screen.dart';

class ICanSenseScreen extends StatelessWidget {
  const ICanSenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.iCanSenseBg,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 16.w, top: 28.h, bottom: 1.h),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: Icon(
                          Icons.arrow_back_ios_rounded,
                          color: const Color(0xFF145A32),
                          size: 30.r,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 24.w,
                      right: 12.w,
                      bottom: 36.h,
                      top: 36.h,
                    ),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        AspectRatio(
                          aspectRatio: 0.90,
                          child: _GameCard(
                            title: l.learnEmotions,
                            image: AppAssets.learnEmotions,
                            onTap: () {
                              if (ModalRoute.of(context)?.isCurrent != true) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LearnEmotionsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 14.w),
                        AspectRatio(
                          aspectRatio: 0.90,
                          child: _GameCard(
                            title: l.matchEmotions,
                            image: AppAssets.matchEmotions,
                            onTap: () {
                              if (ModalRoute.of(context)?.isCurrent != true) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MatchEmotionsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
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
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.title,
    required this.image,
    required this.onTap,
  });

  final String title;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF27AE60),
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: Padding(
                padding: EdgeInsets.fromLTRB(10.w, 14.h, 10.w, 6.h),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Image.asset(
                    image,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
              child: Text(
                title,
                style: GoogleFonts.cherryBombOne(
                  fontSize: 10.sp,
                  color: Colors.white,
                ),
                textAlign: TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
