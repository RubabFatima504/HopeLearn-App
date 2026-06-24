import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class SocialGame extends StatefulWidget {
  const SocialGame({super.key});

  @override
  State<SocialGame> createState() => _SocialGameState();
}

class _SocialGameState extends State<SocialGame> {
  int currentLevel = 0;
  bool showSuccess = false;
  String? activeActionImage;
  final FlutterTts flutterTts = FlutterTts();
  final DateTime _startedAt = DateTime.now();

  final List<Map<String, dynamic>> levels = [
    {
      "title": "Your friend is playing with a toy you want...",
      "mainImage": "assets/images/toy_1.png",
      "options": [
        {
          "label": "Grab it away!",
          "correct": false,
          "actionImage": "assets/images/toy_2.png",
          "feedback": "Oh no! Grabbing makes friends sad. Try asking nicely!",
        },
        {
          "label": "Ask: 'Can I play next?'",
          "correct": true,
          "actionImage": "assets/images/toy_3.png",
          "feedback": "Great job! Asking nicely is a social superpower!",
        },
      ],
    },
    {
      "title": "The slide has a long line of kids.",
      "mainImage": "assets/images/Slide_1_game.png",
      "options": [
        {
          "label": "Wait for my turn",
          "correct": true,
          "actionImage": "assets/images/Slide_2_game.png",
          "feedback": "You are a waiting wonder!",
        },
        {
          "label": "Push to the front",
          "correct": false,
          "actionImage": "assets/images/Slide_3_game.png",
          "feedback": "Pushing isn't safe. Please wait your turn.",
        },
      ],
    },
  ];

  @override
  void initState() {
    super.initState();

    // 🔥 FORCE LANDSCAPE MODE
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _initTts();
  }

  @override
  void dispose() {
    // 🔇 STOP AUDIO WHEN LEAVING SCREEN
    flutterTts.stop();

    // 🔄 RESTORE ORIENTATION
    SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    super.dispose();
  }

  Future<bool> _onWillPop() async {
    await flutterTts.stop(); // stop speech
    return true; // allow back navigation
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
        "Should you... ${level['options'][0]['label']}... or... ${level['options'][1]['label']}";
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
        skillName: 'Social Interaction',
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
                gameId: 'social_interaction',
                durationSeconds:
                    DateTime.now().difference(_startedAt).inSeconds,
                recordProgress: false,
              );
              _speak("You did it! You are a Social Super Hero!");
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

      Future.delayed(const Duration(seconds: 3), () {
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
          title: const Text("Social Superpowers"),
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
              // LEFT SIDE: IMAGE
              Expanded(
                flex: 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    activeActionImage ?? level['mainImage'],
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              SizedBox(width: size.width * 0.02),

              // RIGHT SIDE: CONTENT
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
                            minimumSize: Size(double.infinity, size.height * 0.12),
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Colors.teal, width: 2),
                          ),
                          onPressed: showSuccess ? null : () => checkChoice(opt),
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
                      );
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        ),

        // SUCCESS OVERLAY
        floatingActionButton: showSuccess
            ? Container(
                color: Colors.black.withOpacity(0.8),
                child: const Center(
                  child: Icon(
                    Icons.star,
                    size: 120,
                    color: Colors.yellow,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}