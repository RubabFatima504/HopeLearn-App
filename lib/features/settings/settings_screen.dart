import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/firestore_service.dart';
import '../auth/welcome_screen.dart';

// ── File-private palette (matches parent dashboard design) ────────────────────
const _sBg           = Color(0xFFF5F6F8);
const _sCard         = Colors.white;
const _sPrimary      = Color(0xFF386B8B);
const _sGreen        = Color(0xFF2E8B57);
const _sGreenLight   = Color(0xFFE8F5EE);
const _sRose         = Color(0xFFC0444A);
const _sRoseLight    = Color(0xFFFDEAEA);
const _sText         = Color(0xFF1A1F2E);
const _sTextSub      = Color(0xFF5A6072);
const _sTextMuted    = Color(0xFF9AA0B0);
const _sBorder       = Color(0xFFE4E7EF);
const _sDivider      = Color(0xFFEDEEF2);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _dailySummary    = true;
  bool _weeklyReport    = true;
  bool _achievements    = true;
  bool _sessionReminder = false;
  late Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = FirestoreService.fetchProfile();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = FirebaseAuth.instance.currentUser;
    final parentName = authUser?.displayName?.isNotEmpty == true
        ? authUser!.displayName!
        : authUser?.email?.split('@').first ?? 'Parent';
    final parentEmail = authUser?.email ?? '';

    return Scaffold(
      backgroundColor: _sBg,
      appBar: AppBar(
        backgroundColor: _sCard,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.maybePop(context),
          child: Icon(
            Icons.arrow_back_ios_rounded,
            color: _sPrimary,
            size: 22.r,
          ),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.lexend(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: _sText,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _sDivider),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        children: [
          // ── Profile card ──────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: _sPrimary,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              children: [
                Container(
                  width: 50.r,
                  height: 50.r,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text('👩', style: TextStyle(fontSize: 24.sp)),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parentName,
                        style: GoogleFonts.lexend(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        parentEmail,
                        style: GoogleFonts.lexend(
                          fontSize: 11.sp,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),

          // ── Children + Learning Buddy (real Firestore data) ───────────────
          FutureBuilder<Map<String, dynamic>>(
            future: _profileFuture,
            builder: (context, snap) {
              final data = snap.data ?? {};
              final childName = data['childName'] as String? ?? 'Your Child';
              final childAge  = data['childAge']  as int?    ?? 0;
              final buddy     = data['buddy']     as String? ?? '';
              final ageSub    = childAge > 0 ? 'Age $childAge · Beginner' : 'Beginner';
              final buddySub  = buddy.isNotEmpty ? buddy : 'Not selected';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader('CHILDREN'),
                  SizedBox(height: 6.h),
                  _SectionCard(rows: [
                    _SettingsRow(
                      icon: Icons.person_outline_rounded,
                      label: childName,
                      sub: ageSub,
                      last: true,
                    ),
                  ]),
                  SizedBox(height: 16.h),
                  const _SectionHeader('LEARNING BUDDY'),
                  SizedBox(height: 6.h),
                  _SectionCard(rows: [
                    _SettingsRow(
                      icon: Icons.favorite_border_rounded,
                      label: childName,
                      sub: buddySub,
                      last: true,
                    ),
                  ]),
                  SizedBox(height: 16.h),
                ],
              );
            },
          ),

          // ── Language ──────────────────────────────────────────────────────
          // Header kept bilingual to match original
          const _SectionHeader('LANGUAGE / زبان'),
          SizedBox(height: 6.h),
          // _LanguageTile is UNCHANGED — LanguageScope stays intact
          _LanguageTile(),
          SizedBox(height: 16.h),

          // ── Notifications ─────────────────────────────────────────────────
          const _SectionHeader('NOTIFICATIONS'),
          SizedBox(height: 6.h),
          _SectionCard(rows: [
            _SettingsRow(
              icon: Icons.notifications_outlined,
              label: 'Daily Summary',
              sub: 'End-of-day recap',
              right: _Toggle(
                value: _dailySummary,
                onChange: (v) => setState(() => _dailySummary = v),
              ),
            ),
            _SettingsRow(
              icon: Icons.assignment_outlined,
              label: 'Weekly Report',
              sub: 'Every Sunday',
              right: _Toggle(
                value: _weeklyReport,
                onChange: (v) => setState(() => _weeklyReport = v),
              ),
            ),
            _SettingsRow(
              icon: Icons.local_fire_department_outlined,
              label: 'Achievements',
              sub: 'When a badge is earned',
              right: _Toggle(
                value: _achievements,
                onChange: (v) => setState(() => _achievements = v),
              ),
            ),
            _SettingsRow(
              icon: Icons.access_time_rounded,
              label: 'Session Reminder',
              sub: 'Daily nudge to start',
              right: _Toggle(
                value: _sessionReminder,
                onChange: (v) => setState(() => _sessionReminder = v),
              ),
              last: true,
            ),
          ]),
          SizedBox(height: 16.h),

          // ── Content & Safety ──────────────────────────────────────────────
          const _SectionHeader('CONTENT & SAFETY'),
          SizedBox(height: 6.h),
          _SectionCard(rows: [
            _SettingsRow(
              icon: Icons.lock_outline_rounded,
              label: 'Content Controls',
              sub: 'Difficulty & topic limits',
              onTap: () {},
            ),
            _SettingsRow(
              icon: Icons.access_time_rounded,
              label: 'Screen Time Limit',
              sub: 'Max 30 min/day',
              onTap: () {},
            ),
            _SettingsRow(
              icon: Icons.shield_outlined,
              label: 'Safe Mode',
              sub: 'Always on',
              right: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: _sGreenLight,
                  borderRadius: BorderRadius.circular(99.r),
                ),
                child: Text(
                  'ON',
                  style: GoogleFonts.lexend(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: _sGreen,
                  ),
                ),
              ),
              last: true,
            ),
          ]),
          SizedBox(height: 16.h),

          // ── Subscription ──────────────────────────────────────────────────
          const _SectionHeader('SUBSCRIPTION'),
          SizedBox(height: 6.h),
          _SectionCard(rows: [
            _SettingsRow(
              icon: Icons.credit_card_rounded,
              label: 'HopeLearn Pro',
              sub: 'Billed monthly · Renews May 23',
              onTap: () {},
            ),
            _SettingsRow(
              icon: Icons.help_outline_rounded,
              label: 'Manage Plan',
              sub: 'Upgrade, downgrade or cancel',
              onTap: () {},
              last: true,
            ),
          ]),
          SizedBox(height: 16.h),

          // ── Support ───────────────────────────────────────────────────────
          const _SectionHeader('SUPPORT'),
          SizedBox(height: 6.h),
          _SectionCard(rows: [
            _SettingsRow(
              icon: Icons.help_outline_rounded,
              label: 'Help Center',
              sub: 'Guides & FAQs',
              onTap: () {},
            ),
            _SettingsRow(
              icon: Icons.assignment_outlined,
              label: 'Send Feedback',
              onTap: () {},
            ),
            _SettingsRow(
              icon: Icons.person_outline_rounded,
              label: 'Contact Support',
              onTap: () {},
              last: true,
            ),
          ]),
          SizedBox(height: 16.h),

          // ── Account ───────────────────────────────────────────────────────
          const _SectionHeader('ACCOUNT'),
          SizedBox(height: 6.h),
          _SectionCard(rows: [
            _SettingsRow(
              icon: Icons.lock_outline_rounded,
              label: 'Change Password',
              onTap: () {},
            ),
            _SettingsRow(
              icon: Icons.person_outline_rounded,
              label: 'Sign Out',
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Sign Out'),
                    content: const Text('Are you sure you want to sign out?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Sign Out',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirm != true) return;
                await FirebaseAuth.instance.signOut();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (_) => false,
                );
              },
            ),
            _SettingsRow(
              icon: Icons.close_rounded,
              label: 'Delete Account',
              danger: true,
              last: true,
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete Account'),
                    content: const Text(
                      'This will permanently delete your account and all child data. This cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirm != true) return;
                try {
                  await FirestoreService.deleteAccount();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (_) => false,
                  );
                } on FirebaseAuthException catch (e) {
                  if (!context.mounted) return;
                  if (e.code == 'requires-recent-login') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please sign out and sign in again before deleting your account.'),
                      ),
                    );
                  }
                }
              },
            ),
          ]),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }
}

// ── Section header label ──────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 2.w),
      child: Text(
        title,
        style: GoogleFonts.lexend(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: _sTextMuted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── Grouped card that holds rows ──────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.rows});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _sCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _sBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(children: rows),
    );
  }
}

// ── Single settings row ───────────────────────────────────────────────────────
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    this.sub,
    this.right,
    this.onTap,
    this.danger = false,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String? sub;
  final Widget? right;
  final VoidCallback? onTap;
  final bool danger;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
            child: Row(
              children: [
                Container(
                  width: 32.r,
                  height: 32.r,
                  decoration: BoxDecoration(
                    color: danger ? _sRoseLight : _sBg,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    icon,
                    size: 15.r,
                    color: danger ? _sRose : _sTextSub,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: danger ? _sRose : _sText,
                        ),
                      ),
                      if (sub != null) ...[
                        SizedBox(height: 1.h),
                        Text(
                          sub!,
                          style: GoogleFonts.lexend(
                            fontSize: 11.sp,
                            color: _sTextSub,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (right != null)
                  right!
                else if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 15.r,
                    color: _sTextMuted,
                  ),
              ],
            ),
          ),
          if (!last)
            Divider(
              height: 1,
              thickness: 1,
              color: _sDivider,
              indent: 14.w + 32.r + 12.w,
            ),
        ],
      ),
    );
  }
}

// ── Toggle switch ─────────────────────────────────────────────────────────────
class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChange});
  final bool value;
  final ValueChanged<bool> onChange;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChange,
      activeColor: Colors.white,
      activeTrackColor: _sPrimary,
      inactiveThumbColor: Colors.white,
      inactiveTrackColor: _sBorder,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// LANGUAGE TILE — DO NOT MODIFY — uses LanguageScope for app-wide switching
// ══════════════════════════════════════════════════════════════════════════════

class _LanguageTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = LanguageScope.of(context);
    final isUrdu = provider.isUrdu;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language_rounded,
                  color: AppColors.primary, size: 22.r),
              SizedBox(width: 10.w),
              Text(
                'App Language',
                style: GoogleFonts.nunito(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _LangOption(
                  label: 'English',
                  subLabel: 'English',
                  isSelected: !isUrdu,
                  onTap: () => provider.setEnglish(),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _LangOption(
                  label: 'اردو',
                  subLabel: 'Urdu',
                  isUrdu: true,
                  isSelected: isUrdu,
                  onTap: () => provider.setUrdu(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LangOption extends StatelessWidget {
  const _LangOption({
    required this.label,
    required this.subLabel,
    required this.isSelected,
    required this.onTap,
    this.isUrdu = false,
  });

  final String label;
  final String subLabel;
  final bool isSelected;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
                fontSize: isUrdu ? 20.sp : 16.sp,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.textDark,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              subLabel,
              style: GoogleFonts.nunito(
                fontSize: 12.sp,
                color: isSelected ? Colors.white70 : AppColors.textLight,
              ),
            ),
            if (isSelected) ...[
              SizedBox(height: 6.h),
              Icon(Icons.check_circle_rounded,
                  color: Colors.white, size: 16.r),
            ],
          ],
        ),
      ),
    );
  }
}
