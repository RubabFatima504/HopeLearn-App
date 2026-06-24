import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/localization/app_localizations.dart';
import '../parent_dashboard_screen.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({
    super.key,
    required this.weekly,
    required this.categories,
    required this.child,
  });
  final List<DayData> weekly;
  final List<CategoryData> categories;
  final ChildData child;

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  bool _isWeek = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final insights = l.pdInsightsList;

    // Compute real stats from data
    final weekTotal = widget.weekly.fold(0, (s, d) => s + d.minutes);
    final activeDays = widget.weekly.where((d) => d.minutes > 0).length;
    final avgDay = activeDays == 0 ? 0 : weekTotal ~/ activeDays;
    final bestDay = widget.weekly.isEmpty
        ? null
        : widget.weekly.reduce((a, b) => a.minutes > b.minutes ? a : b);
    final completion = widget.categories.isEmpty
        ? 0
        : widget.categories.map((c) => c.progress).reduce((a, b) => a + b) ~/
              widget.categories.length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header + period toggle ────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l.pdReports,
                style: GoogleFonts.lexend(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: pdPrimary,
                ),
              ),
              Container(
                padding: EdgeInsets.all(3.r),
                decoration: BoxDecoration(
                  color: pdBg,
                  borderRadius: BorderRadius.circular(99.r),
                  border: Border.all(color: pdBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PeriodBtn(
                      label: l.pdWeek,
                      active: _isWeek,
                      onTap: () => setState(() => _isWeek = true),
                    ),
                    _PeriodBtn(
                      label: l.pdMonth,
                      active: !_isWeek,
                      onTap: () => setState(() => _isWeek = false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // ── Minutes per day bar chart ─────────────────────────────────────
          PdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.pdMinutesPerDay,
                  style: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: pdText,
                  ),
                ),
                SizedBox(height: 14.h),
                _BarChart(weekly: widget.weekly, showLabels: true),
              ],
            ),
          ),
          SizedBox(height: 12.h),

          // ── 4-col stat grid ───────────────────────────────────────────────
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10.h,
            crossAxisSpacing: 10.w,
            childAspectRatio: 1.55,
            children: [
              _StatCard(
                value: '${widget.child.sessionsDone}',
                label: l.pdSessions,
                sub: l.pdThisWeekSub,
                color: pdPrimary,
              ),
              _StatCard(
                value: '${avgDay}m',
                label: l.pdAvgDay,
                sub: l.pdMinutes,
                color: pdGreen,
              ),
              _StatCard(
                value: bestDay != null && bestDay.minutes > 0
                    ? l.dayName(bestDay.day)
                    : '-',
                label: l.pdBestDay,
                sub: bestDay != null && bestDay.minutes > 0
                    ? '${bestDay.minutes} ${l.pdMinutes}'
                    : '-',
                color: pdAmber,
              ),
              _StatCard(
                value: '$completion%',
                label: l.pdCompletion,
                sub: l.pdTasksFinished,
                color: pdRose,
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // ── By category breakdown ─────────────────────────────────────────
          PdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.pdByCategory,
                  style: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: pdText,
                  ),
                ),
                SizedBox(height: 12.h),
                ...widget.categories.map(
                  (cat) => Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 22.r,
                          child: Text(
                            cat.emoji,
                            style: TextStyle(fontSize: 17.sp),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l.catLabel(cat.id),
                                    style: GoogleFonts.lexend(
                                      fontSize: 12.sp,
                                      color: pdText,
                                    ),
                                  ),
                                  Text(
                                    '${cat.sessions} ${l.pdSessionsUnit}',
                                    style: GoogleFonts.lexend(
                                      fontSize: 11.sp,
                                      color: pdTextSub,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              PdBar(
                                value: cat.sessions / 18,
                                color: cat.color,
                                height: 5,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),

          // ── Insights ──────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: pdGreenLight,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: pdGreen.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.pdInsights,
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: pdGreen,
                  ),
                ),
                SizedBox(height: 10.h),
                ...insights.asMap().entries.map(
                  (e) => Padding(
                    padding: EdgeInsets.only(
                        bottom: e.key < insights.length - 1 ? 8.h : 0),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            width: 2,
                            decoration: BoxDecoration(
                              color: pdGreen,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              e.value,
                              style: GoogleFonts.lexend(
                                fontSize: 12.sp,
                                color: pdText,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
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

// ── Period toggle button ──────────────────────────────────────────────────────
class _PeriodBtn extends StatelessWidget {
  const _PeriodBtn({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: active ? pdPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(99.r),
        ),
        child: Text(
          label,
          style: GoogleFonts.lexend(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: active ? Colors.white : pdTextSub,
          ),
        ),
      ),
    );
  }
}

// ── Bar chart ─────────────────────────────────────────────────────────────────
class _BarChart extends StatelessWidget {
  const _BarChart({required this.weekly, this.showLabels = false});
  final List<DayData> weekly;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final maxMins =
        weekly.map((d) => d.minutes).fold(0, (a, b) => a > b ? a : b);
    final safeMax = maxMins == 0 ? 1 : maxMins;
    final todayShort = DateFormat('EEE').format(DateTime.now());

    return SizedBox(
      height: 110.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weekly.map((d) {
          final isToday = d.day == todayShort;
          final fraction = d.minutes / safeMax;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (showLabels)
                    Text(
                      d.minutes > 0 ? '${d.minutes}' : '',
                      style: GoogleFonts.lexend(
                        fontSize: 9.sp,
                        color: pdTextSub,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  SizedBox(height: 2.h),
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

// ── Stat card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.sub,
    required this.color,
  });
  final String value;
  final String label;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return PdCard(
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.lexend(
              fontSize: 26.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: GoogleFonts.lexend(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: pdText,
            ),
          ),
          Text(
            sub,
            style: GoogleFonts.lexend(fontSize: 11.sp, color: pdTextSub),
          ),
        ],
      ),
    );
  }
}
