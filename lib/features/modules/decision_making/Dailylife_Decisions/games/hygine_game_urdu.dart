import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class HygieneGameUrdu extends StatefulWidget {
  const HygieneGameUrdu({super.key});

  @override
  State<HygieneGameUrdu> createState() => _HygieneGameUrduState();
}

class _HygieneGameUrduState extends State<HygieneGameUrdu> {
  int currentStep = 0;
  bool showSuccess = false;
  String? activeActionImage;

  final FlutterTts flutterTts = FlutterTts();
  final DateTime _startedAt = DateTime.now();

  final List<Map<String, dynamic>> steps = [
    {
      "question": "تم ابھی ابھی جاگے ہو! سب سے پہلے کیا کرو گے؟",
      "mainImage": "assets/images/morning.png",
      "options": [
        {
          "label": "دانت برش کرنا",
          "image": "assets/images/brush.jpg",
          "actionImage": "assets/images/brushing.png",
          "correct": true,
          "feedback": "زبردست! برش کرنے سے مسکراہٹ صاف رہتی ہے۔"
        },
        {
          "label": "کھیلنا شروع کرنا",
          "image": "assets/images/play.png",
          "actionImage": "assets/images/playing.png",
          "correct": false,
          "feedback": "اوہ نہیں! پہلے صفائی ضروری ہے!"
        },
      ],
    },
    {
      "question": "تم باہر سے آئے ہو۔ اب کیا کرو گے؟",
      "mainImage": "assets/images/outside.png",
      "options": [
        {
          "label": "ہاتھ دھونا",
          "image": "assets/images/wash.jpg",
          "actionImage": "assets/images/washing.png",
          "correct": true,
          "feedback": "بہترین! صاف ہاتھ صحت کے لیے ضروری ہیں۔"
        },
        {
          "label": "کھانا کھانا",
          "image": "assets/images/snack.png",
          "actionImage": "assets/images/eating.png",
          "correct": false,
          "feedback": "گندے ہاتھ بیماری پھیلا سکتے ہیں!"
        },
      ],
    },
    {
      "question": "کھیلنے کے بعد تم پسینے سے بھیگ گئے ہو!",
      "mainImage": "assets/images/sweaty.png",
      "options": [
        {
          "label": "غسل کرنا",
          "image": "assets/images/shower.png",
          "actionImage": "assets/images/showering.png",
          "correct": true,
          "feedback": "زبردست! غسل جسم کو صاف کرتا ہے۔"
        },
        {
          "label": "خوشبو لگانا",
          "image": "assets/images/deodorant.png",
          "actionImage": "assets/images/deodorant_use.png",
          "correct": false,
          "feedback": "یہ کافی نہیں ہے! غسل ضروری ہے۔"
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
    await flutterTts.setLanguage("ur-PK");
    await flutterTts.setPitch(1.1);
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
        step['options'].map((o) => o['label']).join(" یا ");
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
            _speak("شاباش! تم نے حفظان صحت کا کھیل مکمل کر لیا!");
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) Navigator.pop(context);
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
          title: const Text("صفائی کا کھیل"),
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
                          onPressed:
                              showSuccess ? null : () => _handleAnswer(option),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                option['image'],
                                height: size.height * 0.10,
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