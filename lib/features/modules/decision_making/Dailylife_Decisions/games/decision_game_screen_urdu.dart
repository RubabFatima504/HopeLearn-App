import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class DressUpGameUrdu extends StatefulWidget {
  const DressUpGameUrdu({super.key});

  @override
  State<DressUpGameUrdu> createState() => _DressUpGameUrduState();
}

class _DressUpGameUrduState extends State<DressUpGameUrdu> {
  int currentLevel = 0;
  bool showSuccess = false;
  String? activeActionImage;

  final FlutterTts flutterTts = FlutterTts();
  final DateTime _startedAt = DateTime.now();

  final List<Map<String, dynamic>> levels = [
    {
      "title": "بارش ہو رہی ہے! تم کیا پہنو گے؟",
      "mainImage": "assets/images/rainy_season_game_1.png",
      "options": [
        {
          "label": "بارش کوٹ پہنیں",
          "correct": true,
          "actionImage": "assets/images/rainy_season_game_2.png",
          "iconImage": "assets/images/raincoat_icon.png",
          "feedback": "زبردست! بارش کوٹ تمہیں گیلا ہونے سے بچاتا ہے۔"
        },
        {
          "label": "ٹی شرٹ پہنیں",
          "correct": false,
          "actionImage": "assets/images/rainy_season_game_3.png",
          "iconImage": "assets/images/shirt_icon.png",
          "feedback": "اوہ نہیں! تم بھیگ جاؤ گے۔ دوبارہ کوشش کرو!"
        },
      ]
    },
    {
      "title": "آج بہت زیادہ دھوپ اور گرمی ہے!",
      "mainImage": "assets/images/sunny.png",
      "options": [
        {
          "label": "سویٹر پہنیں",
          "correct": false,
          "actionImage": "assets/images/sweater.png",
          "iconImage": "assets/images/sweater_icon.jpg",
          "feedback": "بہت گرم ہے سویٹر کے لیے!"
        },
        {
          "label": "ہلکے کپڑے پہنیں",
          "correct": true,
          "actionImage": "assets/images/tshirt.png",
          "iconImage": "assets/images/tshirt_icon.jpg",
          "feedback": "بہترین! ہلکے کپڑے مناسب ہیں۔"
        },
      ]
    },
    {
      "title": "برف پڑ رہی ہے! ٹھنڈ بہت ہے!",
      "mainImage": "assets/images/snow.png",
      "options": [
        {
          "label": "گرم کپڑے پہنیں",
          "correct": true,
          "actionImage": "assets/images/mittens.png",
          "iconImage": "assets/images/winter_icon.jpg",
          "feedback": "بہت اچھا! گرم کپڑے تمہیں محفوظ رکھتے ہیں۔"
        },
        {
          "label": "سینڈلز پہنیں",
          "correct": false,
          "actionImage": "assets/images/sandals.png",
          "iconImage": "assets/images/sandals_icon.png",
          "feedback": "بہت ٹھنڈ ہے سینڈلز کے لیے!"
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
    _speakLevel();
  }

  Future<void> _speak(String text) async {
    await flutterTts.stop();
    await flutterTts.speak(text);
  }

  void _speakLevel() {
    var level = levels[currentLevel];
    String optionsText =
        "کیا تم ${level['options'][0]['label']} یا ${level['options'][1]['label']} پہنو گے؟";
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
        if (!mounted) return;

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
            _speak("شاباش! تم نے بہترین لباس منتخب کیا!");
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) Navigator.pop(context);
            });
          }
        });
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
          title: const Text("صحیح لباس منتخب کریں"),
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
                                opt['iconImage'],
                                height: size.height * 0.10,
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