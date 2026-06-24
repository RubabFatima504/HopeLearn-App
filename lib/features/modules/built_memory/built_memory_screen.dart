import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/localization/app_localizations.dart';
import 'games/remember_pattern/game_screen.dart';
import 'games/remember_pattern/game/shape_memory_game.dart';
import 'games/match_pieces/screens/splash_screen.dart';
import 'package:flutter/services.dart';


class BuiltMemoryScreen extends StatefulWidget {
  const BuiltMemoryScreen({super.key});

  @override
  State<BuiltMemoryScreen> createState() => _BuiltMemoryScreenState();
}

class _BuiltMemoryScreenState extends State<BuiltMemoryScreen> {
  @override
  void initState() {
    super.initState();

    //  FORCE LANDSCAPE
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
  // No dispose() orientation reset — the Child Dashboard (what this screen
  // returns to) is also landscape, so there's nothing to switch back to.
  // If a portrait-only screen is ever pushed after this module, that
  // screen should set its own orientation in its own initState instead.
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
            AppAssets.builtMemoryBg,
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
                          color: const Color(0xFF7B2D8B),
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
                            title: l.rememberPattern,
                            image: AppAssets.rememberPattern,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GameScreen(
                                  game: ShapeMemoryGame(),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 14.w),
                        AspectRatio(
                          aspectRatio: 0.90,
                          child: _GameCard(
                            title: l.matchPieces,
                            image: AppAssets.matchShape,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SplashScreen(),
                              ),
                            ),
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
  const _GameCard({required this.title, required this.image, required this.onTap});

  final String title;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200.w,
        decoration: BoxDecoration(
          color: const Color(0xFFBB78DA),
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