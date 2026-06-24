
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class ImageSliderScreenUrdu extends StatefulWidget {
  const ImageSliderScreenUrdu({super.key});

  @override
  State<ImageSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<ImageSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/weather_1.png",
      "text":
          "ہیلو، میں علی ہوں۔ آج ہم سیکھیں گے کہ مختلف موسموں میں کون سے کپڑے پہننے چاہییں۔"
    },
    {
      "image": "assets/images/weather_2.png",
      "text": "میں کھڑکی کھولنے جا رہا ہوں۔"
    },
    {
      "image": "assets/images/weather_3.png",
      "text": "ہاں، رکو! میں بھی تمہارے ساتھ کھیلنے باہر آ رہا ہوں۔"
    },
    {
      "image": "assets/images/weather_4.png",
      "text":
          "ہمیشہ باہر جانے سے پہلے موسم چیک کرنا چاہیے۔ میں ہمیشہ باہر جانے سے پہلے موسم چیک کرتا ہوں۔"
    },
    {
      "image": "assets/images/weather_5.png",
      "text": "چلو پہلے باہر جانے سے پہلے موسم چیک کرتے ہیں۔"
    },
    {
      "image": "assets/images/weather_6.png",
      "text":
          "آج ایک روشن اور دھوپ والا دن ہے۔ مجھے گرمی کے موسم کے مطابق کپڑے پہننے چاہییں۔"
    },
    {
      "image": "assets/images/weather_7.png",
      "text":
          "ہمم، مجھے گرمیوں میں کون سے کپڑے پہننے چاہییں؟ ہاں! ہمیں گرمیوں میں ہلکے کپڑے پہننے چاہییں۔"
    },
    {
      "image": "assets/images/weather_8.png",
      "text":
          "آؤ دوبارہ دہرائیں! ہمیں گرمیوں کے موسم میں ہلکے کپڑے پہننے چاہییں۔ اور اب میں باہر جانے کے لیے تیار ہوں۔"
    },
    {
      "image": "assets/images/weather_9.png",
      "text": "میرے ساتھ بولیں: گرمیوں میں ہم ہلکے کپڑے پہنتے ہیں۔"
    },
    {
      "image": "assets/images/weather_10.png",
      "text": "ہم بارش والے دن رین کوٹ پہنتے ہیں۔"
    },
    {
      "image": "assets/images/weather_11.png",
      "text": "سردیوں میں ہم گرم کپڑے پہنتے ہیں۔"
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
