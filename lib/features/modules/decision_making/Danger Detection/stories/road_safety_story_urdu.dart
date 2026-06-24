
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class RoadSliderScreen extends StatefulWidget {
  const RoadSliderScreen({super.key});

  @override
  State<RoadSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<RoadSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/road_1.png",
      "text":
          "ایک دھوپ بھری صبح، علی ماما کے ساتھ سیر کے لیے گیا۔ وہ خوش اور باہر جانے کے لیے پرجوش تھا۔"
    },
    {
      "image": "assets/images/road_2.png",
      "text": "وہ ایک مصروف سڑک پر پہنچے۔ وہاں بہت سی گاڑیاں تیزی سے چل رہی تھیں۔"
    },
    {
      "image": "assets/images/road_3.png",
      "text": "علی فوراً سڑک پار کرنا چاہتا تھا۔ لیکن ماما نے نرمی سے اسے روک دیا۔"
    },
    {
      "image": "assets/images/road_4.png",
      "text":
          "ماما نے سمجھایا کہ ہمیں سڑک صرف زیبرا کراسنگ پر ہی پار کرنی چاہیے۔"
    },
    {
      "image": "assets/images/road_5.png",
      "text": "ماما نے علی کو سکھایا کہ رکیں، بائیں دیکھیں، دائیں دیکھیں، اور پھر دوبارہ بائیں دیکھیں۔"
    },
    {
      "image": "assets/images/road_6.png",
      "text":
          "علی نے ماما کا ہاتھ پکڑا اور محفوظ طریقے سے سڑک پار کی۔"
    },
    {
      "image": "assets/images/road_7.png",
      "text":
          "ماما نے علی کو ٹریفک لائٹ دکھائی۔ سرخ کا مطلب ہے رک جاؤ۔"
    },
    {
      "image": "assets/images/road_8.png",
      "text":
          "جب بتی سبز ہوئی تو چلنا محفوظ تھا۔"
    },
    {
      "image": "assets/images/road_9.png",
      "text": "جلد ہی، علی کو سڑک کی حفاظت کے تمام اصول خود یاد ہو گئے۔"
    },
    {
      "image": "assets/images/road_10.png",
      "text": "علی نے سیکھا کہ سڑک کی حفاظت سب کو محفوظ رکھتی ہے۔"
    },
    {
      "image": "assets/images/road_11.png",
      "text": "زیبرا کراسنگ استعمال کرو، دونوں طرف دیکھو، اور کسی بڑے کا ہاتھ پکڑو۔"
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
