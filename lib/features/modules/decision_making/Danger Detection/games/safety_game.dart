import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class SafetyGame extends StatefulWidget {
  const SafetyGame({super.key});

  @override
  State<SafetyGame> createState() => _SafetyGameState();
}

class _SafetyGameState extends State<SafetyGame> {
  int currentLevel = 0;
  bool showSuccess = false;
  bool showFailure = false;

  final FlutterTts flutterTts = FlutterTts();
  final DateTime _startedAt = DateTime.now();

  final List<Map<String, dynamic>> levels = [
    {
      "title": "Is this safe to touch?",
      "item": "A hot stove with fire",
      "image": "assets/images/stove.png",
      "consequenceImage": "assets/images/stove_burn.png",
      "options": [
        {
          "label": "Safe",
          "correct": false,
          "color": Colors.grey,
          "feedback": "Ouch! That stove is very hot!"
        },
        {
          "label": "Dangerous",
          "correct": true,
          "color": Colors.red,
          "feedback": "Correct! Fire is dangerous."
        },
      ],
    },
    {
      "title": "Water spilled on the floor!",
      "item": "Wet Floor",
      "image": "assets/images/wet_floor.png",
      "consequenceImage": "assets/images/slip_fall.png",
      "options": [
        {
          "label": "Walk over it",
          "correct": false,
          "color": Colors.orange,
          "feedback": "You may slip and fall!"
        },
        {
          "label": "Tell an adult",
          "correct": true,
          "color": Colors.green,
          "feedback": "Good job! Safety first."
        },
      ],
    },
    {
      "title": "Broken glass on ground",
      "item": "Sharp Glass",
      "image": "assets/images/broken_glass.png",
      "consequenceImage": "assets/images/cut_finger.png",
      "options": [
        {
          "label": "Pick it",
          "correct": false,
          "color": Colors.red,
          "feedback": "It can cut you!"
        },
        {
          "label": "Avoid it",
          "correct": true,
          "color": Colors.green,
          "feedback": "Smart choice!"
        },
      ],
    },
    {
      "title": "Medicine bottle found",
      "item": "Medicine",
      "image": "assets/images/medicine.png",
      "consequenceImage": "assets/images/stomach_ache.png",
      "options": [
        {
          "label": "Eat it",
          "correct": false,
          "color": Colors.red,
          "feedback": "Never eat medicine!"
        },
        {
          "label": "Give parents",
          "correct": true,
          "color": Colors.blue,
          "feedback": "Perfect!"
        },
      ],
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
    super.dispose();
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
    _speak(
      "${levels[currentLevel]['title']}... ${levels[currentLevel]['item']}",
    );
  }

  void checkChoice(Map<String, dynamic> opt) async {
    await _speak(opt['feedback']);

    if (opt['correct']) {
      setState(() => showSuccess = true);
      FirestoreService.incrementSkillProgress(
        categoryId: 'decision',
        skillName: 'Danger Detection',
      );

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;

        setState(() {
          showSuccess = false;

          if (currentLevel < levels.length - 1) {
            currentLevel++;
            _speakLevel();
          } else {
            FirestoreService.saveSession(
              category: 'decision',
              gameId: 'danger_detection',
              durationSeconds:
                  DateTime.now().difference(_startedAt).inSeconds,
              recordProgress: false,
            );
            _speak("You finished the game!");

            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) Navigator.pop(context);
            });
          }
        });
      });
    } else {
      setState(() => showFailure = true);

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => showFailure = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = levels[currentLevel];
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text("Safety First!"),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: _speakLevel,
          ),
        ],
      ),

      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(width * 0.03),
              child: Column(
                children: [
                  Text(
                    level['title'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: width * 0.025,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  /// MAIN IMAGE
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Image.asset(
                      level['image'],
                      height: height * 0.25,
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: height * 0.02),

                  Text(
                    level['item'],
                    style: TextStyle(
                      fontSize: width * 0.022,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  SizedBox(height: height * 0.06),

                  /// RESPONSIVE BUTTONS
                  Wrap(
                    spacing: width * 0.03,
                    runSpacing: height * 0.02,
                    children: level['options'].map<Widget>((opt) {
                      return SizedBox(
                        width: width * 0.35,
                        height: height * 0.14,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: opt['color'],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: () => checkChoice(opt),
                          child: Text(
                            opt['label'],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: width * 0.018,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          /// SUCCESS SCREEN
          if (showSuccess)
            Container(
              color: Colors.black.withValues(alpha: 0.8),
              child: const Center(
                child: Icon(Icons.star, size: 120, color: Colors.yellow),
              ),
            ),

          /// FAILURE SCREEN
          if (showFailure)
            Container(
              color: Colors.black.withValues(alpha: 0.9),
              child: Center(
                child: Container(
                  width: width * 0.5,
                  height: height * 0.5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Image.asset(
                    level['consequenceImage'],
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}