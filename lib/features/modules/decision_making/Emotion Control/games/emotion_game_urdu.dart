import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const EmotionGameApp());
}

class EmotionGameApp extends StatelessWidget {
  const EmotionGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: EmotionGameUrdu(),
    );
  }
}

class EmotionGameUrdu extends StatefulWidget {
  const EmotionGameUrdu({super.key});

  @override
  State<EmotionGameUrdu> createState() => _EmotionGameState();
}

class _EmotionGameState extends State<EmotionGameUrdu> {
  final FlutterTts tts = FlutterTts();
  final DateTime _startedAt = DateTime.now();

  int index = 0;
  bool showCorrect = false;
  bool isLocked = false;
  String feedback = "";

  final List<Map<String, dynamic>> levels = [
    {
      "situation": "علی کا کھلونا اس کے دوست نے توڑ دیا۔",
      "emotion": "غصہ",
      "image": "assets/images/level1.png",
    },
    {
      "situation": "علی کی آئس کریم گر گئی",
      "emotion": "اداس",
      "image": "assets/images/level2.png",
    },
    {
      "situation": "علی کو سالگرہ کا تحفہ ملا۔.",
      "emotion": "پرجوش",
      "image": "assets/images/level3.png",
    },
    {
      "situation": "علی پارک جا رہا ہے",
      "emotion": "خوش",
      "image": "assets/images/level4.png",
    },
    {
      "situation":  "علی کی پینسل کھو گئی۔",
      "emotion": "اداس",
      "image": "assets/images/level5.png",
    },
  ];

  final Map<String, Color> emotionColors = {
    "خوش": Colors.yellow.shade200,
    "اداس": Colors.blue.shade200,
    "غصہ": Colors.red.shade200,
    "پرجوش": Colors.orange.shade200,
  };

  final List<Map<String, dynamic>> emotions = [
    {"name": "خوش", "image": "assets/images/happy.png"},
    {"name": "اداس", "image": "assets/images/sad.jpg"},
    {"name": "غصہ", "image": "assets/images/angerly.png"},
    {"name": "پرجوش", "image": "assets/images/excited.png"},
  ];

  @override
  void initState() {
    super.initState();
    speak();
  }

  Future<void> speak() async {
    await tts.setSpeechRate(0.45);
    tts.speak(levels[index]["situation"]);
  }

  void nextLevel() {
    if (index < levels.length - 1) {
      FirestoreService.incrementSkillProgress(
        categoryId: 'decision',
        skillName: 'Emotion Control',
      );
      setState(() {
        index++;
      });
      speak();
    } else {
      FirestoreService.incrementSkillProgress(
        categoryId: 'decision',
        skillName: 'Emotion Control',
      );
      FirestoreService.saveSession(
        category: 'decision',
        gameId: 'emotion_control',
        durationSeconds:
            DateTime.now().difference(_startedAt).inSeconds,
        recordProgress: false,
      );
      tts.speak("بہت اچھا! آپ نے کھیل مکمل کر لیا");
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context); // ✅ only closes this screen
      });
    }
  }

  void checkEmotion(String emotion) {
    if (isLocked) return;

    final correct = levels[index]["emotion"];

    if (emotion == correct) {
      isLocked = true;

      setState(() {
        showCorrect = true;
      });

        tts.speak("شاباش!");


      Future.delayed(const Duration(milliseconds: 900), () {
        setState(() {
          showCorrect = false;
          isLocked = false;
        });
        nextLevel();
      });
    } else {
      setState(() {
        feedback = "دوبارہ کوشش کریں";
      });

      tts.speak("دوبارہ کوشش کریں");

      Future.delayed(const Duration(milliseconds: 800), () {
        setState(() {
          feedback = "";
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = levels[index];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      body: SafeArea(
        child: Stack(
          children: [
            Row(
              children: [
                // LEFT SIDE
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            level["image"],
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          level["situation"],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // RIGHT SIDE
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: emotions.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.5,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemBuilder: (context, i) {
                        final e = emotions[i];

                        return GestureDetector(
                          onTap: () => checkEmotion(e["name"]),
                          child: Container(
                            decoration: BoxDecoration(
                              color: emotionColors[e["name"]],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Image.asset(
                                      e["image"],
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: double.infinity,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.4),
                                      borderRadius: const BorderRadius.only(
                                        bottomLeft: Radius.circular(16),
                                        bottomRight: Radius.circular(16),
                                      ),
                                    ),
                                    child: Text(
                                      e["name"],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),

            // WRONG FEEDBACK
            if (feedback.isNotEmpty)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    feedback,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),

            // CORRECT POPUP
            if (showCorrect)
              Container(
                color: Colors.black38,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 10,
                          color: Colors.black26,
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 80,
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Correct!",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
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
    );
  }
}