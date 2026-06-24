import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/localization/app_localizations.dart';
import '../child_dashboard/child_dashboard_screen.dart';
import '../parent_dashboard/parent_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  void _goToChildDashboard() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ChildDashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.homeBg, fit: BoxFit.cover),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 28.h),

                Text(
                  AppStrings.appName,
                  style: GoogleFonts.cherryBombOne(
                    fontSize: 32.sp,
                    color: AppColors.primary,
                  ),
                ),

                SizedBox(height: 52.h),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _DashboardTile(
                      image: AppAssets.homeChild,
                      label: l.child,
                      onTap: _goToChildDashboard,
                    ),
                    SizedBox(width: 36.w),
                    _DashboardTile(
                      image: AppAssets.homeFamily,
                      label: l.family,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ParentDashboardScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
    required this.image,
    required this.label,
    required this.onTap,
  });

  final String image;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 130.r,
            height: 130.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipOval(
              child: Padding(
                padding: EdgeInsets.all(8.r),
                child: Image.asset(image, fit: BoxFit.contain),
              ),
            ),
          ),

          SizedBox(height: 12.h),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFF4DB8D4),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              label,
              style: GoogleFonts.lexend(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
