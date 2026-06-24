
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class BrushSliderScreenUrdu extends StatefulWidget {
  const BrushSliderScreenUrdu({super.key});

  @override
  State<BrushSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<BrushSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/brush_1.png",
      "text":
          "ایک روشن صبح، علی بڑی مسکراہٹ کے ساتھ جاگا۔ اب اس کے دن کی شروعات کا وقت تھا۔"
    },
    {
      "image": "assets/images/brush_2.png",
      "text": "ناشتے سے پہلے، علی باتھ روم گیا۔ ماما نے پیار سے کہا،علی، اب دانت صاف کرنے کا وقت ہے۔"
    },
    {
      "image": "assets/images/brush_3.png",
      "text": "پہلے علی نے اپنا ٹوتھ برش اٹھایا۔ پھر اس پر تھوڑا سا ٹوتھ پیسٹ لگایا۔"
    },
    {
      "image": "assets/images/brush_4.png",
      "text":
          "علی نے پہلے سامنے والے دانت صاف کیے۔ وہ نرمی سے اوپر نیچے برش کرنے لگا۔"
    },
    {
      "image": "assets/images/brush_5.png",
      "text": "علی نے دونوں طرف کے دانت بھی صاف کیے۔"
    },
    {
      "image": "assets/images/brush_6.png",
      "text":
          "پھر علی نے پچھلے دانت صاف کیے اور اوپر والی جگہ بھی صاف کی جہاں وہ کھانا چباتا ہے۔"
    },
    {
      "image": "assets/images/brush_7.png",
      "text":
          "اس کے بعد علی نے اپنی زبان صاف کی، منہ میں پانی لے کر کلی کی، اور پانی باہر تھوک دیا۔"
    },
    {
      "image": "assets/images/brush_8.png",
      "text":
          "اب علی کے دانت صاف اور تازہ تھے۔ وہ اپنی چمکتی مسکراہٹ پر خوش اور فخر محسوس کر رہا تھا۔"
    },
    {
      "image": "assets/images/brush_9.png",
      "text": "رات کو سونے سے پہلے، علی نے دوبارہ دانت صاف کیے۔ اسے یاد تھا کہ دانت دن میں دو بار صاف کرنے چاہییں۔"
    },
    {
      "image": "assets/images/brush_10.png",
      "text": "علی نے سیکھا کہ صبح اور رات دانت صاف کرنے سے دانت صحت مند اور مضبوط رہتے ہیں۔"
    },
    {
      "image": "assets/images/brush_11.png",
      "text": "اپنے دانت روزانہ دو بار صاف کریں۔ پہلے سامنے والے دانت، پھر دونوں طرف کے دانت، پھر پچھلے دانت اور آخر میں زبان صاف کریں۔ اس کے بعد کلی کریں اور مسکرا دیں "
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
