import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class DressUpGame extends StatefulWidget {
  const DressUpGame({super.key});

  @override
  State<DressUpGame> createState() => _DressUpGameState();
}

class _DressUpGameState extends State<DressUpGame> {
  int currentLevel = 0;
  bool showSuccess = false;
  String? activeActionImage;
  final FlutterTts flutterTts = FlutterTts();
  final DateTime _startedAt = DateTime.now();

  final List<Map<String, dynamic>> levels = [
    {
      "title": "It is raining! What should you wear?",
      "mainImage": "assets/images/rainy_season_game_1.png",
      "options": [
        {
          "label": "Wear a Raincoat",
          "correct": true,
          "actionImage": "assets/images/rainy_season_game_2.png",
            "iconImage": "assets/images/raincoat_icon.png",
          "feedback": "Great! A raincoat keeps you dry!"
        },
        {
          "label": "Wear a T-shirt",
          "correct": false,
          "actionImage": "assets/images/rainy_season_game_3.png",
            "iconImage": "assets/images/shirt_icon.png",
          "feedback": "Oops! You might get wet. Try again!"
        },
      ]
    },
    {
      "title": "It is very sunny and hot!",
      "mainImage": "assets/images/sunny.png",
      "options": [
        {
          "label": "Wear a Sweater",
          "correct": false,
          "actionImage": "assets/images/sweater.png",
          "iconImage": "assets/images/sweater_icon.jpg",
          "feedback": "Too hot for a sweater!"
        },
        {
          "label": "Wear a T-shirt",
          "correct": true,
          "actionImage": "assets/images/tshirt.png",
          "iconImage": "assets/images/tshirt_icon.jpg",
          "feedback": "Perfect! Light clothes are best!"
        },
      ]
    },
    {
      "title": "It is snowing! Brrr!",
      "mainImage": "assets/images/snow.png",
      "options": [
        {
          "label": "Wear Warm Clothes",
          "correct": true,
          "actionImage": "assets/images/mittens.png",
          "iconImage": "assets/images/winter_icon.jpg",
          "feedback": "Yes! Keep your hands warm!"
        },
        {
          "label": "Wear Sandals",
          "correct": false,
          "actionImage": "assets/images/sandals.png",
          "iconImage": "assets/images/sandals_icon.png",
          "feedback": "Too cold for sandals!"
        },
      ]
    },
  ];

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _initTts();
  }

  @override
  void dispose() {
    flutterTts.stop();

    // ✅ restore properly
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);

    super.dispose();
  }

  Future<bool> _onWillPop() async {
    await flutterTts.stop();
    return true;
  }

  void _initTts() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setPitch(1.2);
    await flutterTts.setSpeechRate(0.45);
    _speakLevel();
  }

  Future<void> _speak(String text) async {
    await flutterTts.stop();
    await flutterTts.speak(text);
  }

  void _speakLevel() {
    var level = levels[currentLevel];
    String optionsText =
        "Should you ${level['options'][0]['label']} or ${level['options'][1]['label']}";
    _speak("${level['title']} $optionsText");
  }

  void checkChoice(Map<String, dynamic> opt) async {
    setState(() {
      activeActionImage = opt['actionImage'];
    });

    await _speak(opt['feedback']);

    if (opt['correct']) {
      setState(() => showSuccess = true);
      FirestoreService.incrementSkillProgress(
        categoryId: 'decision',
        skillName: 'Daily Life Decisions',
      );

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            showSuccess = false;
            activeActionImage = null;

            if (currentLevel < levels.length - 1) {
              currentLevel++;
              _speakLevel();
            } else {
              FirestoreService.saveSession(
                category: 'decision',
                gameId: 'daily_life_decisions_dressup',
                durationSeconds:
                    DateTime.now().difference(_startedAt).inSeconds,
                recordProgress: false,
              );
              _speak("Awesome! You dressed perfectly!");
              Future.delayed(const Duration(seconds: 2), () {
                Navigator.pop(context);
              });
            }
          });
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(opt['feedback']),
          backgroundColor: Colors.orange,
        ),
      );

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            activeActionImage = null;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var level = levels[currentLevel];
    final size = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Dress Smart"),
          backgroundColor: Colors.teal,
          actions: [
            IconButton(
              icon: const Icon(Icons.volume_up),
              onPressed: _speakLevel,
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(size.width * 0.02),
          child: Row(
            children: [
              /// LEFT IMAGE
              Expanded(
                flex: 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    activeActionImage ?? level['mainImage'],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.error, color: Colors.red),
                  ),
                ),
              ),

              SizedBox(width: size.width * 0.02),

              /// RIGHT SIDE OPTIONS
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      level['title'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: size.width * 0.02,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: size.height * 0.03),

                    ...level['options'].map<Widget>((opt) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize:
                                Size(double.infinity, size.height * 0.18),
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                                color: Colors.teal, width: 2),
                          ),
                          onPressed:
                              showSuccess ? null : () => checkChoice(opt),
                          child: Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Image.asset(
      opt['iconImage'],   // 👈 HERE your icon image is used
      height: size.height * 0.10,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.image_not_supported),
    ),
    const SizedBox(width: 10),

    Flexible(
      child: Text(
        opt['label'],
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: size.width * 0.018,
          color: Colors.teal,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  ],
),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        ),

        /// SUCCESS OVERLAY
        floatingActionButton: showSuccess
            ? Container(
                color: Colors.black.withOpacity(0.8),
                child: const Center(
                  child: Icon(Icons.star,
                      size: 120, color: Colors.yellow),
                ),
              )
            : null,
      ),
    );
  }
}