
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class SleepSliderScreenUrdu extends StatefulWidget {
  const SleepSliderScreenUrdu({super.key});

  @override
  State<SleepSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<SleepSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/sleep_1.png",
      "text":
          "علی شام کو گھر میں ہے۔ اس نے اپنا ہوم ورک مکمل کر لیا ہے۔ اب وہ اپنے کھلونوں سے کھیل رہا ہے۔ علی بہت خوش محسوس کر رہا ہے۔"
    },
    {
      "image": "assets/images/sleep_2.png",
      "text": "وقت آہستہ آہستہ گزر رہا ہے۔ رات دیر ہونے لگی ہے۔ علی ابھی تک اپنے کھلونوں سے کھیل رہا ہے۔ اسے وقت کا احساس نہیں ہو رہا۔"
    },
    {
      "image": "assets/images/sleep_3.png",
      "text": "اب بہت رات ہو چکی ہے۔ علی ابھی بھی جاگ رہا ہے۔ اس کا جسم تھوڑا تھکا ہوا محسوس کر رہا ہے۔ لیکن وہ پھر بھی کھیلتا جا رہا ہے۔"
    },
    {
      "image": "assets/images/sleep_4.png",
      "text":
          "علی بہت دیر سے سونے جاتا ہے۔ کمرہ خاموش اور اندھیرا ہے۔ اب علی بہت تھکا ہوا ہے۔ وہ آہستہ آہستہ سو جاتا ہے۔"
    },
    {
      "image": "assets/images/sleep_5.png",
      "text": "اب صبح ہو گئی ہے۔ سورج چمک رہا ہے۔ علی جاگنے کی کوشش کرتا ہے۔ لیکن وہ بہت تھکا ہوا محسوس کرتا ہے۔"
    },
    {
      "image": "assets/images/sleep_6.png",
      "text":
          "علی وقت پر جاگ نہیں سکا۔ وہ آج اسکول نہیں جا پایا۔ اسکول بس پہلے ہی جا چکی ہے۔ علی اداس محسوس کر رہا ہے۔"
    },
    {
      "image": "assets/images/sleep_7.png",
      "text":
          "علی ناشتے کے وقت اپنی ماما کے ساتھ بیٹھا ہے۔ وہ تھوڑا الجھن میں ہے۔ علی ماما سے پوچھتا ہے، میں صبح جلدی کیوں نہیں جاگ سکا؟”"
    },
    {
      "image": "assets/images/sleep_8.png",
      "text":
          "ماما نرمی سے سمجھاتی ہیں: اگر ہم دیر سے سوتے ہیں تو ہم تھکاوٹ محسوس کرتے ہیں۔ ہم صبح جلدی نہیں جاگ سکتے۔ جلدی سونا ہمیں تازہ اور چست محسوس کرنے میں مدد دیتا ہے۔"
    },
    {
      "image": "assets/images/sleep_9.png",
      "text": "بعد میں علی پارک جاتا ہے۔ وہ وہاں اپنے دوست سے ملتا ہے۔ اس کا دوست بہت خوش اور پرجوش نظر آ رہا ہے۔"
    },
    {
      "image": "assets/images/sleep_10.png",
      "text": "اس کا دوست اسے ایک خاص بات بتاتا ہے۔ آج اسکول میں ایک مزے دار سرگرمی ہوئی تھی۔ سب بچوں نے سیکھنے اور کھیلنے سے بہت لطف اٹھایا۔"
    },
    {
      "image": "assets/images/sleep_11.png",
      "text": "علی کو ایک اہم بات سمجھ آتی ہے۔ اگر وہ جلدی سو جاتا تو وہ اسکول جا سکتا تھا۔ اس نے آج ایک مزے دار سرگرمی مس کر دی۔ علی کو تھوڑا افسوس محسوس ہوتا ہے۔"
    },
    {
      "image": "assets/images/sleep_12.png",
      "text": "علی ایک نیا سبق سیکھتا ہے۔ جلدی سونا بہت ضروری ہے۔ یہ ہمیں وقت پر جاگنے میں مدد دیتا ہے۔ علی فیصلہ کرتا ہے کہ وہ ہر رات جلدی سوئے گا۔"
    },
  ];

  @override
  void initState() {
    super.initState();

    // 🔥 Force landscape mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _initTts();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speak(slides[0]["text"]!);
    });
  }

  Future<void> _initTts() async {
    await _tts.setLanguage("ur-PAK");
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.1);
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 200));
    await _tts.speak(text);
  }

  void _onPageChanged(int index) {
    setState(() {
      currentIndex = index;
    });

    _speak(slides[index]["text"]!);

    if (index == slides.length - 1) {
      _markProgress();
    }
  }

  void _markProgress() {
    if (_progressSaved) return;
    _progressSaved = true;
    FirestoreService.incrementSkillProgress(
      categoryId: 'decision',
      skillName: 'Daily Life Decisions',
    );
  }

  void _nextPage() {
    if (currentIndex < slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _pageController.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: Stack(
        children: [
          // 📖 SLIDER
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: slides.length,
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    slides[index]["image"]!,
                    fit: BoxFit.cover,
                  ),

                  Container(
                    color: Colors.black.withOpacity(0.35),
                  ),

                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        slides[index]["text"]!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              blurRadius: 8,
                              color: Colors.black,
                              offset: Offset(2, 2),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // 🔙 BACK BUTTON (NEW ADDITION)
          Positioned(
            top: 40,
            left: 15,
            child: SafeArea(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),

          // 👉 NEXT ARROW BUTTON
          Positioned(
            right: 20,
            bottom: 160,
            child: FloatingActionButton(
              backgroundColor: const Color.fromARGB(216, 206, 192, 192),
              onPressed: _nextPage,
              child: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
