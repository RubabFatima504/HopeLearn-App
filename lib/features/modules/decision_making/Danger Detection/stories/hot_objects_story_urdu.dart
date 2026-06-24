
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class HotSliderScreen extends StatefulWidget {
  const HotSliderScreen({super.key});

  @override
  State<HotSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<HotSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/hot_1.png",
      "text":
          "ایک دھوپ بھری صبح، علی کچن میں گیا۔ وہ متجسس تھا اور دریافت کرنے کے لیے تیار تھا۔"
    },
    {
      "image": "assets/images/hot_2.png",
      "text": "ماما چولہے پر ناشتہ پکا رہی تھیں۔ دیگچی بہت گرم تھی۔"
    },
    {
      "image": "assets/images/hot_3.png",
      "text": "علی دیکھنا چاہتا تھا کہ ماما کیا بنا رہی ہیں۔ وہ چولہے کے قریب جانے لگا۔"
    },
    {
      "image": "assets/images/hot_4.png",
      "text":
          "ماما نے نرمی سے علی کو روک لیا۔ وہ اسے محفوظ رکھنا چاہتی تھیں۔"
    },
    {
      "image": "assets/images/hot_5.png",
      "text": "ماما نے سمجھایا کہ گرم چیزیں ہمارے ہاتھ جلا سکتی ہیں۔ انہوں نے علی کو کہا کہ وہ چولہے سے دور رہے۔"
    },
    {
      "image": "assets/images/hot_6.png",
      "text":
          "علی نے غور سے سنا۔ وہ پیچھے ہٹ گیا اور محفوظ فاصلے پر رہا۔"
    },
    {
      "image": "assets/images/hot_7.png",
      "text":
          "بعد میں، علی نے ایک گرم استری دیکھی۔ اسے ماما کی بات یاد آئی اور وہ اس سے دور رہا۔"
    },
    {
      "image": "assets/images/hot_8.png",
      "text":
          "علی نے صحیح کام کیا۔ اس نے مدد کے لیے ماما کو بلایا۔"
    },
    {
      "image": "assets/images/hot_9.png",
      "text": "ماما کو علی پر فخر ہوا۔ اس نے سیکھ لیا تھا کہ خود کو محفوظ کیسے رکھنا ہے۔"
    },
    {
      "image": "assets/images/hot_10.png",
      "text": "علی نے سیکھا کہ گرم چیزوں سے دور رہنا ہمیں محفوظ رکھتا ہے۔"
    },
    {
      "image": "assets/images/hot_11.png",
      "text": "گرم چیزیں ہمیں نقصان پہنچا سکتی ہیں۔ دور رہو اور مدد کے لیے کسی بڑے سے پوچھو۔"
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
      skillName: 'Danger Detection',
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
                    color: const Color.fromARGB(255, 240, 234, 234).withOpacity(0.35),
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
