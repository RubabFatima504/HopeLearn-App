import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/firestore_service.dart';
import '../settings/settings_screen.dart';
import 'tabs/overview_tab.dart';
import 'tabs/progress_tab.dart';

// ── Design palette ────────────────────────────────────────────────────────────
const Color pdBg = Color(0xFFF5F6F8);
const Color pdCard = Colors.white;
const Color pdPrimary = Color(0xFF386B8B);
const Color pdPrimaryLight = Color(0xFFEBF3F8);
const Color pdPrimaryMid = Color(0xFFC4DBE8);
const Color pdGreen = Color(0xFF2E8B57);
const Color pdGreenLight = Color(0xFFE8F5EE);
const Color pdAmber = Color(0xFFC47A1E);
const Color pdAmberLight = Color(0xFFFDF3E3);
const Color pdRose = Color(0xFFC0444A);
const Color pdRoseLight = Color(0xFFFDEAEA);
const Color pdText = Color(0xFF1A1F2E);
const Color pdTextSub = Color(0xFF5A6072);
const Color pdTextMuted = Color(0xFF9AA0B0);
const Color pdBorder = Color(0xFFE4E7EF);
const Color pdDivider = Color(0xFFEDEEF2);

// ── Data models ───────────────────────────────────────────────────────────────
class ChildData {
  const ChildData({
    required this.name,
    required this.age,
    required this.avatar,
    required this.level,
    required this.streak,
    required this.weekTimeMin,
    required this.totalTimeMin,
    required this.overallPercent,
    required this.sessionsDone,
  });
  final String name;
  final int age;
  final String avatar;
  final String level;
  final int streak;
  final int weekTimeMin;
  final int totalTimeMin;
  final int overallPercent;
  final int sessionsDone;
}

class SkillData {
  const SkillData({
    required this.name,
    required this.progress,
    required this.done,
    required this.total,
  });
  final String name;
  final int progress; // 0–100
  final int done;
  final int total;
}

class CategoryData {
  const CategoryData({
    required this.id,
    required this.label,
    required this.emoji,
    required this.progress,
    required this.sessions,
    required this.color,
    required this.lightColor,
    required this.skills,
  });
  final String id;
  final String label;
  final String emoji;
  final int progress; // 0–100
  final int sessions;
  final Color color;
  final Color lightColor;
  final List<SkillData> skills;
}

class DayData {
  const DayData({required this.day, required this.minutes});
  final String day; // e.g. "Mon"
  final int minutes;
}

// ── Static sample data (replaced with real data in functional phase) ───────────
const kChild = ChildData(
  name: 'Aisha',
  age: 8,
  avatar: '🌟',
  level: 'Beginner',
  streak: 7,
  weekTimeMin: 38,
  totalTimeMin: 142,
  overallPercent: 57,
  sessionsDone: 48,
);

const kCategories = <CategoryData>[
  CategoryData(
    id: 'everyday',
    label: 'Everyday Basics',
    emoji: '🏠',
    progress: 72,
    sessions: 18,
    color: pdPrimary,
    lightColor: pdPrimaryLight,
    skills: [
      SkillData(name: 'Morning Routine', progress: 90, done: 9, total: 10),
      SkillData(name: 'Dressing & Hygiene', progress: 80, done: 8, total: 10),
      SkillData(name: 'Meal Times', progress: 60, done: 6, total: 10),
      SkillData(name: 'Tidying Up', progress: 40, done: 4, total: 10),
    ],
  ),
  CategoryData(
    id: 'comm',
    label: 'Communication',
    emoji: '💬',
    progress: 55,
    sessions: 14,
    color: pdGreen,
    lightColor: pdGreenLight,
    skills: [
      SkillData(name: 'Greetings', progress: 95, done: 19, total: 20),
      SkillData(name: 'Asking for Help', progress: 70, done: 7, total: 10),
      SkillData(name: 'Expressing Feelings', progress: 40, done: 4, total: 10),
      SkillData(name: 'Turn Taking', progress: 30, done: 3, total: 10),
    ],
  ),
  CategoryData(
    id: 'learning',
    label: 'Basic Learning',
    emoji: '📚',
    progress: 43,
    sessions: 11,
    color: pdAmber,
    lightColor: pdAmberLight,
    skills: [
      SkillData(name: 'Numbers 1–10', progress: 85, done: 17, total: 20),
      SkillData(name: 'Colors & Shapes', progress: 60, done: 6, total: 10),
      SkillData(name: 'Letters A–Z', progress: 30, done: 3, total: 10),
      SkillData(name: 'Simple Words', progress: 20, done: 2, total: 10),
    ],
  ),
  CategoryData(
    id: 'decision',
    label: 'Decision Making',
    emoji: '🧩',
    progress: 28,
    sessions: 7,
    color: pdRose,
    lightColor: pdRoseLight,
    skills: [
      SkillData(name: 'Simple Choices', progress: 65, done: 13, total: 20),
      SkillData(name: 'Yes / No', progress: 50, done: 5, total: 10),
      SkillData(name: 'Problem Solving', progress: 10, done: 1, total: 10),
      SkillData(name: 'Planning Steps', progress: 5, done: 1, total: 20),
    ],
  ),
];

const kWeekly = <DayData>[
  DayData(day: 'Mon', minutes: 22),
  DayData(day: 'Tue', minutes: 35),
  DayData(day: 'Wed', minutes: 18),
  DayData(day: 'Thu', minutes: 40),
  DayData(day: 'Fri', minutes: 28),
  DayData(day: 'Sat', minutes: 12),
  DayData(day: 'Sun', minutes: 0),
];

// ── Shared UI primitives ──────────────────────────────────────────────────────

/// Styled card container matching the design
class PdCard extends StatelessWidget {
  const PdCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.onTap,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: double.infinity,
        padding: padding ?? EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: color ?? pdCard,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: pdBorder),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 6,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// Thin horizontal progress bar
class PdBar extends StatelessWidget {
  const PdBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 6.0,
    this.bgColor = pdDivider,
  });
  final double value; // 0.0–1.0
  final Color color;
  final double height;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: bgColor,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

// ── Screen shell ──────────────────────────────────────────────────────────────
class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  int _tab = 0;
  late Future<DashboardSnapshot> _snapFuture;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _snapFuture = FirestoreService.fetchDashboard();
  }

  void _reload() {
    setState(() {
      _snapFuture = FirestoreService.fetchDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pdBg,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(onBack: () => Navigator.maybePop(context)),
            const Divider(height: 1, thickness: 1, color: pdDivider),
            Expanded(
              child: FutureBuilder<DashboardSnapshot>(
                future: _snapFuture,
                builder: (context, snap) {
                  // Use real data if available, fall back to static sample data
                  final child = snap.data?.child ?? kChild;
                  final categories = snap.data?.categories ?? kCategories;
                  final weekly = snap.data?.weekly ?? kWeekly;

                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: pdPrimary),
                    );
                  }

                  return IndexedStack(
                    index: _tab,
                    children: [
                      OverviewTab(
                        child: child,
                        categories: categories,
                        weekly: weekly,
                        onSeeAllProgress: () => setState(() => _tab = 1),
                      ),
                      ProgressTab(categories: categories),
                      const SizedBox.shrink(),
                    ],
                  );
                },
              ),
            ),
            _BottomNav(
              tab: _tab,
              onTabChanged: (t) {
                if (t == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ).then((_) => _reload());
                } else {
                  setState(() => _tab = t);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Top bar ───────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      color: pdCard,
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 32.r,
              height: 32.r,
              decoration: BoxDecoration(
                color: pdPrimaryLight,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: pdPrimary,
                size: 16.r,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            'HopeLearn',
            style: GoogleFonts.lexend(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: pdPrimary,
            ),
          ),
          const Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: pdAmberLight,
              borderRadius: BorderRadius.circular(99.r),
            ),
            child: Text(
              l.pdParentBadge,
              style: GoogleFonts.lexend(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: pdAmber,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom navigation ─────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.tab, required this.onTabChanged});
  final int tab;
  final ValueChanged<int> onTabChanged;

  static const _icons = [
    Icons.home_rounded,
    Icons.bar_chart_rounded,
    Icons.settings_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = [l.pdOverview, l.pdProgress, l.pdSettings];

    return Container(
      color: pdCard,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1, thickness: 1, color: pdDivider),
          Padding(
            padding: EdgeInsets.only(top: 8.h, bottom: 18.h),
            child: Row(
              children: List.generate(_icons.length, (i) {
                final active = tab == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onTabChanged(i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36.r,
                          height: 28.r,
                          decoration: BoxDecoration(
                            color: active ? pdPrimaryLight : Colors.transparent,
                            borderRadius: BorderRadius.circular(99.r),
                          ),
                          child: Icon(
                            _icons[i],
                            size: 18.r,
                            color: active ? pdPrimary : pdTextMuted,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          labels[i],
                          style: GoogleFonts.lexend(
                            fontSize: 10.sp,
                            fontWeight: active
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: active ? pdPrimary : pdTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
