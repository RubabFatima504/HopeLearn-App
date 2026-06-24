import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/localization/app_localizations.dart';
import '../parent_dashboard_screen.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key, required this.categories});
  final List<CategoryData> categories;

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  String? _selectedId;

  CategoryData? get _selected => _selectedId == null
      ? null
      : widget.categories.firstWhere((c) => c.id == _selectedId);

  @override
  Widget build(BuildContext context) {
    final sel = _selected;
    return sel != null
        ? _DetailView(
            cat: sel,
            onBack: () => setState(() => _selectedId = null),
          )
        : _ListView(
            categories: widget.categories,
            onSelect: (id) => setState(() => _selectedId = id),
          );
  }
}

// ── Category list ─────────────────────────────────────────────────────────────
class _ListView extends StatelessWidget {
  const _ListView({required this.categories, required this.onSelect});
  final List<CategoryData> categories;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.pdLearningProgress,
            style: GoogleFonts.lexend(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: pdPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            l.pdTapCategory,
            style: GoogleFonts.lexend(fontSize: 12.sp, color: pdTextSub),
          ),
          SizedBox(height: 16.h),
          ...categories.map(
            (cat) => Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: PdCard(
                onTap: () => onSelect(cat.id),
                child: Row(
                  children: [
                    Container(
                      width: 46.r,
                      height: 46.r,
                      decoration: BoxDecoration(
                        color: cat.lightColor,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Center(
                        child: Text(
                          cat.emoji,
                          style: TextStyle(fontSize: 22.sp),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l.catLabel(cat.id),
                                style: GoogleFonts.lexend(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: pdText,
                                ),
                              ),
                              Text(
                                '${cat.progress}%',
                                style: GoogleFonts.lexend(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: cat.color,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          PdBar(
                            value: cat.progress / 100,
                            color: cat.color,
                            height: 6,
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            '${cat.sessions} ${l.pdSessionsUnit} · ${cat.skills.length} ${l.pdSkillsUnit}',
                            style: GoogleFonts.lexend(
                              fontSize: 11.sp,
                              color: pdTextSub,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16.r,
                      color: pdTextMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Category detail (drill-down) ──────────────────────────────────────────────
class _DetailView extends StatelessWidget {
  const _DetailView({required this.cat, required this.onBack});
  final CategoryData cat;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Container(
          color: pdCard,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              GestureDetector(
                onTap: onBack,
                child: Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    color: pdBg,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: pdBorder),
                  ),
                  child: Icon(Icons.arrow_back_rounded, size: 18.r, color: pdText),
                ),
              ),
              SizedBox(width: 10.w),
              Text(cat.emoji, style: TextStyle(fontSize: 20.sp)),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.catLabel(cat.id),
                      style: GoogleFonts.lexend(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: pdText,
                      ),
                    ),
                    Text(
                      '${cat.sessions} ${l.pdSessionsUnit} · ${cat.progress}% ${l.pdComplete}',
                      style: GoogleFonts.lexend(fontSize: 11.sp, color: pdTextSub),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: pdDivider),

        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 24.h),
            child: Column(
              children: [
                PdCard(
                  color: cat.lightColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l.pdOverall,
                            style: GoogleFonts.lexend(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: pdText,
                            ),
                          ),
                          Text(
                            '${cat.progress}%',
                            style: GoogleFonts.lexend(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w700,
                              color: cat.color,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      PdBar(
                        value: cat.progress / 100,
                        color: cat.color,
                        height: 10,
                        bgColor: Colors.white.withValues(alpha: 0.6),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),

                ...cat.skills.map(
                  (s) => Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: PdCard(
                      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  l.skillName(s.name),
                                  style: GoogleFonts.lexend(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: pdText,
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.w, vertical: 2.h),
                                decoration: BoxDecoration(
                                  color: pdBg,
                                  borderRadius: BorderRadius.circular(99.r),
                                ),
                                child: Text(
                                  '${s.done}/${s.total}',
                                  style: GoogleFonts.lexend(
                                    fontSize: 11.sp,
                                    color: pdTextSub,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          PdBar(value: s.progress / 100, color: cat.color, height: 7),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
