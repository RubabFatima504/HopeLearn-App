import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class SocialGameUrdu extends StatefulWidget {
  const SocialGameUrdu({super.key});

  @override
  State<SocialGameUrdu> createState() => _SocialGameState();
}

class _SocialGameState extends State<SocialGameUrdu> {
  int currentLevel = 0;
  bool showSuccess = false;
  String? activeActionImage;
  final FlutterTts flutterTts = FlutterTts();
  final DateTime _startedAt = DateTime.now();

  final List<Map<String, dynamic>> levels = [
    {
      "title": "آپ کا دوست ایک کھلونے کے ساتھ کھیل رہا ہے جو آپ کو بھی چاہیے...",
      "mainImage": "assets/images/toy_1.png",
      "options": [
        {
          "label": "زبردستی چھین لو!",
          "correct": false,
          "actionImage": "assets/images/toy_2.png",
          "feedback": "اوہ نہیں! چھیننے سے دوست اداس ہو جاتا ہے۔ نرمی سے مانگیں!",
        },
        {
          "label": "پوچھیں: کیا میں بھی کھیل سکتا ہوں؟",
          "correct": true,
          "actionImage": "images/social/toy_3.png",
          "feedback": "زبردست! نرمی سے پوچھنا ایک اچھی عادت ہے!",
        },
      ],
    },
    {
      "title": "سلائیڈ پر بچوں کی لمبی لائن لگی ہوئی ہے۔",
      "mainImage": "assets/images/slide_1.png",
      "options": [
        {
          "label": "اپنی باری کا انتظار کریں",
          "correct": true,
          "actionImage": "assets/images/slide_2.png",
          "feedback": "واہ! انتظار کرنا ایک اچھی عادت ہے!",
        },
        {
          "label": "دھکا دے کر آگے جائیں",
          "correct": false,
          "actionImage": "assets/images/slide_3.png",
          "feedback": "دھکا دینا محفوظ نہیں ہے۔ اپنی باری کا انتظار کریں۔",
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

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    super.dispose();
  }

  Future<bool> _onWillPop() async {
    await flutterTts.stop();
    return true;
  }

  void _initTts() async {
    await flutterTts.setLanguage("ur-PK");
    await flutterTts.setPitch(1.1);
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
        "کیا آپ کریں گے... ${level['options'][0]['label']}... یا... ${level['options'][1]['label']}";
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
              _speak("شاباش! آپ ایک سماجی ہیرو ہیں!");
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
          title: const Text("سوشل سپر پاورز"),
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