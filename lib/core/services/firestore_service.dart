import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hopelearn/features/parent_dashboard/parent_dashboard_screen.dart';

// ── Internal session model ────────────────────────────────────────────────────
class _Session {
  final String category;
  final String gameId;
  final DateTime completedAt;
  final int durationSeconds;
  const _Session({
    required this.category,
    required this.completedAt,
    required this.durationSeconds,
    this.gameId = '',
  });
}

// ── Category + skill metadata (fixed structure) ───────────────────────────────
const _kCategoryMeta = [
  _CatMeta(
    id: 'everyday',
    label: 'Everyday Basics',
    emoji: '🏠',
    color: pdPrimary,
    lightColor: pdPrimaryLight,
    skills: [
      _SkillMeta('Learn Colors', total: 10),
      _SkillMeta('Learn Shapes', total: 10),
      _SkillMeta('Trace Alphabets', total: 7),
    ],
  ),
  _CatMeta(
    id: 'comm',
    label: 'Communication',
    emoji: '💬',
    color: pdGreen,
    lightColor: pdGreenLight,
    skills: [
      _SkillMeta('Emotions', total: 18),
      _SkillMeta('Animals', total: 22),
      _SkillMeta('Daily Needs', total: 55),
      _SkillMeta('Colors', total: 14),
      _SkillMeta('Body Parts', total: 16),
      _SkillMeta('Home & Family', total: 24),
      _SkillMeta('School', total: 27),
      _SkillMeta('Hygiene', total: 19),
      _SkillMeta('Play', total: 30),
      _SkillMeta('Requests', total: 16),
    ],
  ),
  _CatMeta(
    id: 'learning',
    label: 'Basic Learning',
    emoji: '📚',
    color: pdAmber,
    lightColor: pdAmberLight,
    skills: [
      _SkillMeta('Learn Numbers', total: 10),
      _SkillMeta('Match Numbers', total: 10),
      _SkillMeta('Learn Emotions', total: 10),
      _SkillMeta('Match Emotions', total: 10),
      _SkillMeta('Remember Pattern', total: 10),
      _SkillMeta('Match Pieces - Level 1', total: 3),
      _SkillMeta('Match Pieces - Level 2', total: 4),
      _SkillMeta('Match Pieces - Level 3', total: 6),
    ],
  ),
  _CatMeta(
    id: 'decision',
    label: 'Decision Making',
    emoji: '🧩',
    color: pdRose,
    lightColor: pdRoseLight,
    skills: [
      _SkillMeta('Social Interaction', total: 7),
      _SkillMeta('Danger Detection', total: 9),
      _SkillMeta('Emotion Control', total: 10),
      _SkillMeta('Daily Life Decisions', total: 11),
    ],
  ),
];

class _CatMeta {
  final String id, label, emoji;
  final dynamic color, lightColor;
  final List<_SkillMeta> skills;
  const _CatMeta({
    required this.id,
    required this.label,
    required this.emoji,
    required this.color,
    required this.lightColor,
    required this.skills,
  });
}

class _SkillMeta {
  final String name;
  final int total;
  const _SkillMeta(this.name, {required this.total});
}

// ── FirestoreService ──────────────────────────────────────────────────────────
class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;
  static DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = _uid;
    return uid == null ? null : _db.collection('users').doc(uid);
  }

  static const _gameSkillMap = <String, List<String>>{
    'learn_numbers': ['learning', 'Learn Numbers'],
    'match_numbers': ['learning', 'Match Numbers'],
    'learn_emotions': ['learning', 'Learn Emotions'],
    'match_emotions': ['learning', 'Match Emotions'],
    'remember_pattern': ['learning', 'Remember Pattern'],

    // Decision Making
    'social_interaction': ['decision', 'Social Interaction'],
    'danger_detection': ['decision', 'Danger Detection'],
    'emotion_control': ['decision', 'Emotion Control'],
    'daily_life_decisions': ['decision', 'Daily Life Decisions'],

    // Everyday Basics
    'learn_colors': ['everyday', 'Learn Colors'],
    'learn_shapes': ['everyday', 'Learn Shapes'],
    'trace_alphabets': ['everyday', 'Trace Alphabets'],

    // Match Pieces Levels
    'match_pieces_l1': ['learning', 'Match Pieces - Level 1'],
    'match_pieces_l2': ['learning', 'Match Pieces - Level 2'],
    'match_pieces_l3': ['learning', 'Match Pieces - Level 3'],
  };

  static Future<void> saveSession({
    required String category,
    required String gameId,
    required int durationSeconds,
    bool recordProgress = true,
  }) async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.collection('gameSessions').add({
      'category': category,
      'gameId': gameId,
      'completedAt': FieldValue.serverTimestamp(),
      'durationSeconds': durationSeconds,
    });
    if (recordProgress) {
      await _incrementSkill(doc, gameId, amount: null);
    }
  }

  static Future<void> incrementSkillProgress({
    required String categoryId,
    required String skillName,
    int amount = 1,
  }) async {
    final doc = _userDoc;
    if (doc == null) return;
    final meta = _kCategoryMeta.firstWhere((m) => m.id == categoryId);
    final skillMeta = meta.skills.firstWhere((s) => s.name == skillName);
    await doc.collection('categoryProgress').doc(categoryId).set(
      {
        'skills': {
          skillName: {
            'done': FieldValue.increment(amount),
            'total': skillMeta.total,
          },
        },
      },
      SetOptions(
        mergeFields: ['skills.$skillName.done', 'skills.$skillName.total'],
      ),
    );
  }

  static Future<void> addLevelProgress(String gameId) async {
    final doc = _userDoc;
    if (doc == null) return;
    await _incrementSkill(doc, gameId, amount: 1);
  }

  // ── Safe variants (Everyday Basics & Match Pieces only) ─────────────────────
  // NEW, ADDITIONAL methods — saveSession, addLevelProgress, and
  // _incrementSkill above are completely untouched, so every other module
  // (Communication, Decision Making, the rest of Basic Learning) keeps
  // calling them exactly as before, with zero behavior change.
  //
  // Why these exist: _incrementSkill's mergeFields uses dotted STRING paths
  // ('skills.$skillName.done'), which doesn't reliably resolve when
  // skillName contains spaces or hyphens (e.g. 'Learn Colors',
  // 'Match Pieces - Level 1') — increments silently fail to accumulate,
  // sticking at 1 regardless of how many times the call fires.
  // FieldPath(['skills', skillName, 'done']) takes skillName as one literal
  // segment, with no string-parsing ambiguity, so it accumulates correctly.
  // Only Everyday Basics' and Match Pieces' game files call these.
  static Future<void> addLevelProgressSafe(String gameId) async {
    final doc = _userDoc;
    if (doc == null) return;
    await _incrementSkillSafe(doc, gameId, amount: 1);
  }

  static Future<void> saveSessionSafe({
    required String category,
    required String gameId,
    required int durationSeconds,
  }) async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.collection('gameSessions').add({
      'category': category,
      'gameId': gameId,
      'completedAt': FieldValue.serverTimestamp(),
      'durationSeconds': durationSeconds,
    });
    await _incrementSkillSafe(doc, gameId, amount: null);
  }

  static Future<void> _incrementSkillSafe(
    DocumentReference<Map<String, dynamic>> doc,
    String gameId, {
    required int? amount,
  }) async {
    final skill = _gameSkillMap[gameId];
    if (skill == null) return;
    final catId = skill[0];
    final skillName = skill[1];
    final meta = _kCategoryMeta.firstWhere((m) => m.id == catId);
    final skillMeta = meta.skills.firstWhere((s) => s.name == skillName);
    final increment = amount ?? skillMeta.total;
    await doc.collection('categoryProgress').doc(catId).set(
      {
        'skills': {
          skillName: {
            'done': FieldValue.increment(increment),
            'total': skillMeta.total,
          },
        },
      },
      SetOptions(
        mergeFields: [
          FieldPath(['skills', skillName, 'done']),
          FieldPath(['skills', skillName, 'total']),
        ],
      ),
    );
  }

  static Future<void> _incrementSkill(
    DocumentReference<Map<String, dynamic>> doc,
    String gameId, {
    required int? amount,
  }) async {
    final skill = _gameSkillMap[gameId];
    if (skill == null) return;
    final catId = skill[0];
    final skillName = skill[1];
    final meta = _kCategoryMeta.firstWhere((m) => m.id == catId);
    final skillMeta = meta.skills.firstWhere((s) => s.name == skillName);
    final increment = amount ?? skillMeta.total;
    await doc.collection('categoryProgress').doc(catId).set(
      {
        'skills': {
          skillName: {
            'done': FieldValue.increment(increment),
            'total': skillMeta.total,
          },
        },
      },
      SetOptions(
        mergeFields: [
          FieldPath(['skills', skillName, 'done']),
          FieldPath(['skills', skillName, 'total']),
        ],
      ),
    );
  }

  static Future<void> updateSkillProgress({
    required String categoryId,
    required String skillName,
    required int done,
    required int total,
  }) async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.collection('categoryProgress').doc(categoryId).set({
      'skills': {
        skillName: {'done': done, 'total': total},
      },
    }, SetOptions(merge: true));
  }

  static Future<void> saveChildProfile({
    required String name,
    required int age,
    required String buddy,
  }) async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.set({
      'childName': name,
      'childAge': age,
      'buddy': buddy,
    }, SetOptions(merge: true));
  }

  static Future<void> deleteAccount() async {
    final doc = _userDoc;
    if (doc != null) {
      for (final sub in ['gameSessions', 'categoryProgress']) {
        final snap = await doc.collection(sub).get();
        for (final d in snap.docs) {
          await d.reference.delete();
        }
      }
      await doc.delete();
    }
    await FirebaseAuth.instance.currentUser?.delete();
  }

  static Future<Map<String, dynamic>> fetchProfile() async {
    final doc = _userDoc;
    if (doc == null) return {};
    final snap = await doc.get();
    return snap.data() ?? {};
  }

  static Future<DashboardSnapshot> fetchDashboard() async {
    final now = DateTime.now();
    final weekStart = _midnightOf(
      now.subtract(Duration(days: now.weekday - 1)),
    );

    final doc = _userDoc;
    if (doc == null) return _emptySnapshot(now, weekStart);

    final results = await Future.wait([
      doc.get(),
      doc.collection('gameSessions').orderBy('completedAt').get(),
      doc.collection('categoryProgress').get(),
    ]);

    final userSnap = results[0] as DocumentSnapshot<Map<String, dynamic>>;
    final sessionsSnap = results[1] as QuerySnapshot<Map<String, dynamic>>;
    final progressSnap = results[2] as QuerySnapshot<Map<String, dynamic>>;

    final profile = userSnap.data() ?? {};
    final childName = profile['childName'] as String? ?? 'Child';
    final childAge = (profile['childAge'] as int?) ?? 0;
    final buddy = profile['buddy'] as String? ?? '';

    final sessions = sessionsSnap.docs.map((d) {
      final data = d.data();
      return _Session(
        category: data['category'] as String? ?? '',
        gameId: data['gameId'] as String? ?? '',
        completedAt: (data['completedAt'] as Timestamp?)?.toDate() ?? now,
        durationSeconds: (data['durationSeconds'] as int?) ?? 0,
      );
    }).toList();

    final totalSeconds = sessions.fold(0, (s, e) => s + e.durationSeconds);
    final weekSessions = sessions.where(
      (s) => s.completedAt.isAfter(weekStart),
    );
    final weekSeconds = weekSessions.fold(0, (s, e) => s + e.durationSeconds);

    int streak = 0;
    DateTime checkDay = _midnightOf(now);
    while (true) {
      final dayEnd = checkDay.add(const Duration(days: 1));
      final has = sessions.any(
        (s) =>
            !s.completedAt.isBefore(checkDay) && s.completedAt.isBefore(dayEnd),
      );
      if (!has) break;
      streak++;
      checkDay = checkDay.subtract(const Duration(days: 1));
    }

    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final weekly = List.generate(7, (i) {
      final day = weekStart.add(Duration(days: i));
      final dayEnd = day.add(const Duration(days: 1));
      final mins =
          sessions
              .where(
                (s) =>
                    !s.completedAt.isBefore(day) &&
                    s.completedAt.isBefore(dayEnd),
              )
              .fold(0, (s, e) => s + e.durationSeconds) ~/
          60;
      return DayData(day: dayLabels[i], minutes: mins);
    });

    final progressMap = {for (final d in progressSnap.docs) d.id: d.data()};

    final categories = _kCategoryMeta.map((meta) {
      // ========== COMMUNICATION CATEGORY - SPECIAL HANDLING ==========
      if (meta.id == 'comm') {
        // Tumhare 'comm' document se data lao
        final commData = progressMap['comm'] ?? {};
        final commSkills = (commData['skills'] as Map<String, dynamic>?) ?? {};

        // Sab 10 categories ka progress calculate karo
        final skills = meta.skills.map((sm) {
          final categoryData = commSkills[sm.name] as Map? ?? {};
          final done = categoryData['done'] as int? ?? 0;
          final total = sm.total;
          final pct = total > 0 ? ((done / total) * 100).round() : 0;

          return SkillData(
            name: sm.name,
            progress: pct,
            done: done,
            total: total,
          );
        }).toList();

        // Overall progress = sab categories ka combined
        int totalDone = 0;
        int totalItems = 0;
        for (var skill in skills) {
          totalDone += skill.done;
          totalItems += skill.total;
        }
        final overallProgress = totalItems > 0
            ? ((totalDone / totalItems) * 100).round()
            : 0;

        return CategoryData(
          id: meta.id,
          label: meta.label,
          emoji: meta.emoji,
          progress: overallProgress,
          sessions: totalDone,
          color: meta.color,
          lightColor: meta.lightColor,
          skills: skills,
        );
      }

      // ========== BAKI CATEGORIES (everyday, learning, decision) ==========
      // WAISA KA WAISA - KOI CHANGE NAHI
      final catData = progressMap[meta.id] ?? {};
      final skillsData = (catData['skills'] as Map<String, dynamic>?) ?? {};
      final catSessions = sessions.where((s) => s.category == meta.id).length;

      final skills = meta.skills.map((sm) {
        final sd = (skillsData[sm.name] as Map<String, dynamic>?) ?? {};
        final raw = (sd['done'] as int?) ?? 0;
        final total = sm.total;
        final done = raw.clamp(0, total);
        final pct = total == 0 ? 0 : ((done / total) * 100).round();
        return SkillData(
          name: sm.name,
          progress: pct,
          done: done,
          total: total,
        );
      }).toList();

      final avgProgress = skills.isEmpty
          ? 0
          : skills.map((s) => s.progress).reduce((a, b) => a + b) ~/
                skills.length;

      return CategoryData(
        id: meta.id,
        label: meta.label,
        emoji: meta.emoji,
        progress: avgProgress,
        sessions: catSessions,
        color: meta.color,
        lightColor: meta.lightColor,
        skills: skills,
      );
    }).toList();

    final overallPercent = categories.isEmpty
        ? 0
        : categories.map((c) => c.progress).reduce((a, b) => a + b) ~/
              categories.length;

    return DashboardSnapshot(
      child: ChildData(
        name: childName,
        age: childAge,
        avatar: buddy,
        level: 'Beginner',
        streak: streak,
        weekTimeMin: weekSeconds ~/ 60,
        totalTimeMin: totalSeconds ~/ 60,
        overallPercent: overallPercent,
        sessionsDone: sessions.length,
      ),
      categories: categories,
      weekly: weekly,
    );
  }

  static DateTime _midnightOf(DateTime d) => DateTime(d.year, d.month, d.day);

  static DashboardSnapshot _emptySnapshot(DateTime now, DateTime weekStart) {
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final weekly = List.generate(
      7,
      (i) => DayData(day: dayLabels[i], minutes: 0),
    );
    final categories = _kCategoryMeta
        .map(
          (meta) => CategoryData(
            id: meta.id,
            label: meta.label,
            emoji: meta.emoji,
            progress: 0,
            sessions: 0,
            color: meta.color,
            lightColor: meta.lightColor,
            skills: meta.skills
                .map(
                  (s) => SkillData(
                    name: s.name,
                    progress: 0,
                    done: 0,
                    total: s.total,
                  ),
                )
                .toList(),
          ),
        )
        .toList();
    return DashboardSnapshot(
      child: const ChildData(
        name: 'Child',
        age: 0,
        avatar: '',
        level: 'Beginner',
        streak: 0,
        weekTimeMin: 0,
        totalTimeMin: 0,
        overallPercent: 0,
        sessionsDone: 0,
      ),
      categories: categories,
      weekly: weekly,
    );
  }
}

class DashboardSnapshot {
  final ChildData child;
  final List<CategoryData> categories;
  final List<DayData> weekly;
  const DashboardSnapshot({
    required this.child,
    required this.categories,
    required this.weekly,
  });
}
