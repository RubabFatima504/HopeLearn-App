import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class HygieneGame extends StatefulWidget {
  const HygieneGame({super.key});

  @override
  State<HygieneGame> createState() => _HygieneGameState();
}

class _HygieneGameState extends State<HygieneGame> {
  int currentStep = 0;
  bool showSuccess = false;
  String? activeActionImage;

  final FlutterTts flutterTts = FlutterTts();
  final DateTime _startedAt = DateTime.now();

  final List<Map<String, dynamic>> steps = [
    {
      "question": "You just woke up! What should you do first?",
      "mainImage": "assets/images/morning.png",
      "options": [
        {
          "label": "Brush Teeth",
          "image": "assets/images/brush.jpg",
          "actionImage": "assets/images/brushing.png",
          "correct": true,
          "feedback": "Great job! Brushing keeps your smile clean!"
        },
        {
          "label": "Go Play",
          "image": "assets/images/play.png",
          "actionImage": "assets/images/playing.png",
          "correct": false,
          "feedback": "Oops! You should brush first!"
        },
      ],
    },
    {
      "question": "You came from outside. What now?",
      "mainImage": "assets/images/outside.png",
      "options": [
        {
          "label": "Wash Hands",
          "image": "assets/images/wash.jpg",
          "actionImage": "assets/images/washing.png",
          "correct": true,
          "feedback": "Perfect! Clean hands keep you healthy!"
        },
        {
          "label": "Eat Food",
          "image": "assets/images/snack.png",
          "actionImage": "assets/images/eating.png",
          "correct": false,
          "feedback": "Dirty hands can make you sick!"
        },
      ],
    },
    {
      "question": "You are sweaty after playing!",
      "mainImage": "assets/images/sweaty.png",
      "options": [
        {
          "label": "Take Shower",
          "image": "assets/images/shower.png",
          "actionImage": "assets/images/showering.png",
          "correct": true,
          "feedback": "Awesome! A shower cleans your body!"
        },
        {
          "label": "Use Deodorant",
          "image": "assets/images/deodorant.png",
          "actionImage": "assets/images/deodorant_use.png",
          "correct": false,
          "feedback": "Not enough! You need a shower!"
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
    _speakQuestion();
  }

  Future<void> _speak(String text) async {
    await flutterTts.stop();
    await flutterTts.speak(text);
  }

  void _speakQuestion() {
    var step = steps[currentStep];
    String optionsText =
        step['options'].map((o) => o['label']).join(" or ");
    _speak("${step['question']} $optionsText");
  }

  void _handleAnswer(Map<String, dynamic> option) async {
    setState(() {
      activeActionImage = option['actionImage'];
    });

    await _speak(option['feedback']);

    if (option['correct']) {
      setState(() => showSuccess = true);
      FirestoreService.incrementSkillProgress(
        categoryId: 'decision',
        skillName: 'Daily Life Decisions',
      );

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;

        setState(() {
          showSuccess = false;
          activeActionImage = null;

          if (currentStep < steps.length - 1) {
            currentStep++;
            _speakQuestion();
          } else {
            FirestoreService.saveSession(
              category: 'decision',
              gameId: 'daily_life_decisions_hygiene',
              durationSeconds:
                  DateTime.now().difference(_startedAt).inSeconds,
              recordProgress: false,
            );
            _speak("Great job! You finished the hygiene game!");
            Future.delayed(const Duration(seconds: 2), () {
              Navigator.pop(context);
            });
          }
        });
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(option['feedback']),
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
    var step = steps[currentStep];
    final size = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Hygiene Game"),
          backgroundColor: Colors.green,
          actions: [
            IconButton(
              icon: const Icon(Icons.volume_up),
              onPressed: _speakQuestion,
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
                    activeActionImage ?? step['mainImage'],
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              SizedBox(width: size.width * 0.02),

              /// RIGHT SIDE
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      step['question'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: size.width * 0.02,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: size.height * 0.03),

                    ...step['options'].map<Widget>((option) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize:
                                Size(double.infinity, size.height * 0.20),
                            backgroundColor: Colors.white,
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: showSuccess
                              ? null
                              : () => _handleAnswer(option),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                option['image'],
                                height: size.height * 0.10,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(height: size.height * 0.015),
                              Text(
                                option['label'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: size.width * 0.018,
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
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