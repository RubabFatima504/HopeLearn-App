import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_assets.dart';
import 'games/learn_and_play/screens/splash_screen.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'games/learn_and_play/utils/game_state.dart';

class EverydayBasicsScreen extends StatefulWidget {
  const EverydayBasicsScreen({super.key});

  @override
  State<EverydayBasicsScreen> createState() => _EverydayBasicsScreenState();
}

class _EverydayBasicsScreenState extends State<EverydayBasicsScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GameState>(
      create: (_) => GameState(),
      child: _EverydayBasicsBody(),
    );
  }
}

class _EverydayBasicsBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gs = context.read<GameState>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.everydaybasicsbg,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Top bar ─────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.only(left: 16.w, top: 28.h, bottom: 1.h),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: Icon(
                          Icons.arrow_back_ios_rounded,
                          color: const Color.fromARGB(255, 235, 119, 73),
                          size: 30.r,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Game cards ───────────────────────────────────────────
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
                            title: 'Colors/Shapes/Tracing',
                            image: AppAssets.coloring,
                            onTap: () => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => ChangeNotifierProvider.value(
      value: gs,
      child: const SplashScreen(),
    ),
  ),
),
                          ),
                        ),
                        SizedBox(width: 14.w),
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

// ── Game Card ─────────────────────────────────────────────────────────────────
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
        width: 200.w,
        decoration: BoxDecoration(
          color: const Color.fromARGB(236, 246, 149, 111),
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
