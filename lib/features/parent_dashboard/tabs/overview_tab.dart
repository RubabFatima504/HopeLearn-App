import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/localization/app_localizations.dart';
import '../parent_dashboard_screen.dart';

class OverviewTab extends StatelessWidget {
  const OverviewTab({
    super.key,
    required this.child,
    required this.categories,
    required this.weekly,
    required this.onSeeAllProgress,
  });

  final ChildData child;
  final List<CategoryData> categories;
  final List<DayData> weekly;
  final VoidCallback onSeeAllProgress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final today = DateFormat('EEEE, d MMM y').format(DateTime.now());

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Greeting row ──────────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      today,
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        color: pdTextMuted,
                        letterSpacing: 0.3,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      l.pdParentDashboard,
                      style: GoogleFonts.lexend(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: pdPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: pdCard,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: pdBorder),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 6,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.notifications_outlined,
                  color: pdTextSub,
                  size: 17.r,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),

          // ── Hero card ─────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: pdPrimary,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F386B8B),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: streak
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.pdActiveStreak,
                        style: GoogleFonts.lexend(
                          fontSize: 11.sp,
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${child.streak} ${l.pdDays}',
                        style: GoogleFonts.lexend(
                          fontSize: 30.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        '${child.weekTimeMin} ${l.pdMinThisWeek}',
                        style: GoogleFonts.lexend(
                          fontSize: 12.sp,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                // Right: overall %
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l.pdOverall,
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        color: Colors.white70,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${child.overallPercent}%',
                      style: GoogleFonts.lexend(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      l.pdCompleted,
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),

          // ── 2-col stat pills ──────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: PdCard(
                  padding: EdgeInsets.all(14.r),
                  child: Row(
                    children: [
                      Container(
                        width: 36.r,
                        height: 36.r,
                        decoration: BoxDecoration(
                          color: pdGreenLight,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.access_time_rounded,
                          color: pdGreen,
                          size: 17.r,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${child.totalTimeMin} ${l.pdMin}',
                            style: GoogleFonts.lexend(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: pdText,
                            ),
                          ),
                          Text(
                            l.pdTotalTime,
                            style: GoogleFonts.lexend(
                              fontSize: 11.sp,
                              color: pdTextSub,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: PdCard(
                  padding: EdgeInsets.all(14.r),
                  child: Row(
                    children: [
                      Container(
                        width: 36.r,
                        height: 36.r,
                        decoration: BoxDecoration(
                          color: pdAmberLight,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.format_list_bulleted_rounded,
                          color: pdAmber,
                          size: 17.r,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${child.sessionsDone} ${l.pdDoneLabel}',
                            style: GoogleFonts.lexend(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: pdText,
                            ),
                          ),
                          Text(
                            l.pdSessions,
                            style: GoogleFonts.lexend(
                              fontSize: 11.sp,
                              color: pdTextSub,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // ── Learning Progress card ────────────────────────────────────────
          PdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l.pdLearningProgress,
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: pdText,
                      ),
                    ),
                    GestureDetector(
                      onTap: onSeeAllProgress,
                      child: Text(
                        l.pdSeeAll,
                        style: GoogleFonts.lexend(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: pdPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                ...categories.map(
                  (cat) => Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(cat.emoji, style: TextStyle(fontSize: 14.sp)),
                            SizedBox(width: 6.w),
                            Expanded(
                              child: Text(
                                l.catLabel(cat.id),
                                style: GoogleFonts.lexend(
                                  fontSize: 12.sp,
                                  color: pdText,
                                ),
                              ),
                            ),
                            Text(
                              '${cat.progress}%',
                              style: GoogleFonts.lexend(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                                color: cat.color,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5.h),
                        PdBar(value: cat.progress / 100, color: cat.color),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),

          // ── This Week chart ───────────────────────────────────────────────
          PdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.pdThisWeek,
                  style: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: pdText,
                  ),
                ),
                SizedBox(height: 14.h),
                _WeeklyChart(weekly: weekly),
                SizedBox(height: 10.h),
                const Divider(height: 1, color: pdDivider),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Text.rich(
                      TextSpan(
                        text: '${l.pdTotal} ',
                        style: GoogleFonts.lexend(
                            fontSize: 11.sp, color: pdTextSub),
                        children: [
                          TextSpan(
                            text: '${child.weekTimeMin} ${l.pdMin}',
                            style: GoogleFonts.lexend(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: pdText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Text.rich(
                      TextSpan(
                        text: '${l.pdAvgDay} ',
                        style: GoogleFonts.lexend(
                            fontSize: 11.sp, color: pdTextSub),
                        children: [
                          TextSpan(
                            text: '${weekly.where((d) => d.minutes > 0).isEmpty ? 0 : child.weekTimeMin ~/ weekly.where((d) => d.minutes > 0).length} ${l.pdMin}',
                            style: GoogleFonts.lexend(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: pdText,
                            ),
                          ),
                        ],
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

// ── Weekly bar chart ──────────────────────────────────────────────────────────
class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.weekly});
  final List<DayData> weekly;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final maxMins = weekly
        .map((d) => d.minutes)
        .fold(0, (a, b) => a > b ? a : b);
    final safeMax = maxMins == 0 ? 1 : maxMins;
    final todayShort = DateFormat('EEE').format(DateTime.now());

    return SizedBox(
      height: 80.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weekly.map((d) {
          final isToday = d.day == todayShort;
          final fraction = d.minutes / safeMax;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: pdDivider,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: fraction.clamp(0.0, 1.0),
                        widthFactor: 1.0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isToday ? pdPrimary : pdPrimaryMid,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    l.dayName(d.day),
                    style: GoogleFonts.lexend(
                      fontSize: 9.sp,
                      color: pdTextMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
