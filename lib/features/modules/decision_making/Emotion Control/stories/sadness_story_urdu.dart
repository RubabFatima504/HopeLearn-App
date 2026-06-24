import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class SadSliderScreenUrdu extends StatefulWidget {
  const SadSliderScreenUrdu({super.key});

  @override
  State<SadSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<SadSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

 final List<Map<String, String>> slides = [
  {
    "image": "assets/images/sad_1.png",
    "text":
        "علی کو اپنا نرم خرگوش والا کھلونا کوکو بہت پسند تھا۔ وہ کوکو کو ہر جگہ اپنے ساتھ لے جاتا تھا کیونکہ اس سے اسے خوشی اور سکون محسوس ہوتا تھا۔"
  },
  {
    "image": "assets/images/sad_2.png",
    "text":
        "ایک دھوپ والے دن، علی اپنی امی کے ساتھ پارک گیا۔ وہ خوشی سے کوکو کو اپنے ساتھ لے کر گیا۔"
  },
  {
    "image": "assets/images/sad_3.png",
    "text":
        "علی نے کوکو کو بینچ پر رکھ دیا جب وہ جوس پی رہا تھا اور کھیل کے میدان کو دیکھ رہا تھا۔"
  },
  {
    "image": "assets/images/sad_4.png",
    "text":
        "پھر علی دوڑ کر سلائیڈ پر کھیلنے چلا گیا۔ وہ ہنسا اور تھوڑی دیر بہت مزے سے کھیلا۔"
  },
  {
    "image": "assets/images/sad_5.png",
    "text":
        "جب علی واپس آیا تو کوکو وہاں نہیں تھا۔ اس کا پسندیدہ کھلونا غائب تھا۔"
  },
  {
    "image": "assets/images/sad_6.png",
    "text":
        "علی بہت اداس ہو گیا۔ وہ رونا چاہتا تھا کیونکہ اسے کوکو بہت یاد آ رہا تھا۔"
  },
  {
    "image": "assets/images/sad_7.png",
    "text":
        "علی کو یاد آیا کہ گہری سانسیں لینی چاہئیں۔ آہستہ آہستہ اس کی اداسی کم ہونے لگی۔"
  },
  {
    "image": "assets/images/sad_8.png",
    "text":
        "علی نے مدد مانگی، اور پھر سب نے مل کر پارک میں کوکو کو تلاش کیا۔"
  },
  {
    "image": "assets/images/sad_9.png",
    "text":
        "جلد ہی ایک اور بچے نے پھولوں کے پاس کوکو کو ڈھونڈ لیا اور واپس لے آیا۔"
  },
  {
    "image": "assets/images/sad_10.png",
    "text":
        "علی مسکرایا اور بولا، “جب ہمیں دکھ ہو تو ہم سانس لے سکتے ہیں، پرسکون رہ سکتے ہیں اور مدد مانگ سکتے ہیں۔”"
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
      skillName: 'Emotion Control',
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
