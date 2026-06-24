import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_assets.dart';
import '../../core/localization/app_localizations.dart';
import '../modules/everyday_basics/everyday_basics_screen.dart';
import '../modules/built_memory/built_memory_screen.dart';
import '../modules/i_can_sense/i_can_sense_screen.dart';
import '../modules/numbers_in_action/numbers_in_action_screen.dart';
import '../modules/communicate/communicate_screen.dart';
import '../modules/decision_making/decision.dart';

class _CardData {
  const _CardData({
    required this.title,
    required this.image,
    required this.cardColor,
    required this.gameCount,
    required this.screen,
  });
  final String title;
  final String image;
  final Color cardColor;
  final String gameCount;
  final Widget screen;
}

List<_CardData> _buildCards(AppLocalizations l) => [
  _CardData(
    title: l.everydayBasics,
    image: AppAssets.everydayBasics,
    cardColor: const Color(0xFFB89EF0),
    gameCount: l.gamesCount,
    screen: const EverydayBasicsScreen(),
  ),
  _CardData(
    title: l.builtMemory,
    image: AppAssets.builtMemory,
    cardColor: const Color(0xFFBB78DA),
    gameCount: l.gamesCount,
    screen: const BuiltMemoryScreen(),
  ),
  _CardData(
    title: l.iCanSense,
    image: AppAssets.iCanSense,
    cardColor: const Color(0xFF5DC96A),
    gameCount: l.gamesCount,
    screen: const ICanSenseScreen(),
  ),
  _CardData(
    title: l.numbersInAction,
    image: AppAssets.everydayBasics,
    cardColor: const Color(0xFFE88A4A),
    gameCount: l.gamesCount,
    screen: const NumbersInActionScreen(),
  ),
  _CardData(
    title: l.communicate,
    image: AppAssets.builtMemory,
    cardColor: const Color(0xFF5BBCE0),
    gameCount: l.gamesCount,
    screen: const CommunicateScreen(),
  ),
  _CardData(
    title: l.decisionMaking,
    image: AppAssets.iCanSense,
    cardColor: const Color(0xFFE85D8A),
    gameCount: l.gamesCount,
    screen: const DecisionMakingScreen(),
  ),
];

class ChildDashboardScreen extends StatefulWidget {
  const ChildDashboardScreen({super.key});

  @override
  State<ChildDashboardScreen> createState() => _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends State<ChildDashboardScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cards = _buildCards(l);
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.childDashboardBg,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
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
                                l.family,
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
                            Text(
                              '0/6',
                              style: GoogleFonts.cherryBombOne(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Image.asset(AppAssets.homeChild, height: 24.h),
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
                      itemCount: cards.length,
                      separatorBuilder: (_, __) => SizedBox(width: 14.w),
                      itemBuilder: (context, index) {
                        return AspectRatio(
                          aspectRatio: 0.90,
                          child: _CategoryCard(data: cards[index]),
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
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.data});
  final _CardData data;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => data.screen),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: data.cardColor,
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
                    data.image,
                    fit: BoxFit.cover,
                    width: double.infinity,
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
                    data.title,
                    style: GoogleFonts.cherryBombOne(
                      fontSize: 12.sp,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    data.gameCount,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lexend(
                      fontSize: 10.sp,
                      color: Colors.white.withValues(alpha: 0.9),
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
