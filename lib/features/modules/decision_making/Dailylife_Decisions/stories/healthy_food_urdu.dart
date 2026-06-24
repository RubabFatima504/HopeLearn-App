
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class FoodSliderScreenUrdu extends StatefulWidget {
  const FoodSliderScreenUrdu({super.key});

  @override
  State<FoodSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<FoodSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/food_1.png",
      "text":
          "علی صبح اٹھتا ہے۔ وہ کچن میں جاتا ہے۔ میز پر وہ دو چیزیں دیکھتا ہے: صحت مند پھل اور غیر صحت مند (جنک) کھانا۔"
    },
    {
      "image": "assets/images/food_2.png",
      "text": "علی دونوں کھانوں کو دیکھتا ہے۔ چپس چمکدار اور دلچسپ لگ رہے ہیں۔ پھل تازہ اور رنگ برنگے نظر آ رہے ہیں۔ علی کو سمجھ نہیں آ رہا کہ وہ کیا چنے۔"
    },
    {
      "image": "assets/images/food_3.png",
      "text": "علی چپس اور کینڈی کا انتخاب کرتا ہے۔ وہ انہیں خوشی سے کھاتا ہے۔ وہ میٹھے اور کرنچی لگتے ہیں۔ علی بہت خوش اور پرجوش محسوس کرتا ہے۔"
    },
    {
      "image": "assets/images/food_4.png",
      "text":
          "کچھ وقت بعد، علی تھکا ہوا محسوس کرتا ہے۔ اس کا جسم سست ہو جاتا ہے۔ اسے کھیلنے کا دل نہیں کرتا۔ علی خاموشی سے بیٹھ جاتا ہے۔"
    },
    {
      "image": "assets/images/food_5.png",
      "text": "علی کی ماما کمرے میں آتی ہیں۔ وہ نرمی سے اس کے پاس بیٹھتی ہیں۔ وہ پوچھتی ہیں کہ وہ کیسا محسوس کر رہا ہے۔ وہ اسے صحت مند کھانا دکھاتی ہیں اور پیار سے سمجھاتی ہیں۔"
    },
    {
      "image": "assets/images/food_6.png",
      "text":
          "پھل ہمیں توانائی اور طاقت دیتے ہیں۔ جنک فوڈ جسم کو بڑھنے میں مدد نہیں دیتا۔ علی غور سے سنتا ہے۔"
    },
    {
      "image": "assets/images/food_7.png",
      "text":
          "علی ایک سیب کا ٹکڑا چکھتا ہے۔ پھر وہ ایک کیلا کھاتا ہے۔ اس کا ذائقہ تازہ اور اچھا لگتا ہے۔ علی کو آہستہ آہستہ بہتر محسوس ہونے لگتا ہے۔"
    },
    {
      "image": "assets/images/food_8.png",
      "text":
          "علی کو اپنی توانائی واپس آتی محسوس ہوتی ہے۔ وہ آہستہ آہستہ کھڑا ہوتا ہے۔ وہ دوبارہ چست محسوس کرتا ہے۔ علی مسکرانا شروع کر دیتا ہے۔"
    },
    {
      "image": "assets/images/food_9.png",
      "text": "علی اپنے کھلونوں سے کھیلتا ہے۔ وہ مضبوط اور خوش محسوس کرتا ہے۔ وہ حرکت کرتا ہے اور اپنے کھیل کے وقت سے لطف اندوز ہوتا ہے۔ صحت مند کھانا اسے توانائی دیتا ہے۔"
    },
    {
      "image": "assets/images/food_10.png",
      "text": "علی دوبارہ کچن میں جاتا ہے۔ اس بار وہ پھل چنتا ہے۔ وہ اعتماد سے مسکراتا ہے۔ اس نے ایک صحت مند انتخاب کیا۔"
    },
    {
      "image": "assets/images/food_11.png",
      "text": "صحت مند کھانا ہمارے جسم کو مضبوط رکھتا ہے۔ یہ ہمیں کھیلنے اور سیکھنے کے لیے توانائی دیتا ہے۔ صحت مند کھانا منتخب کرنا ہمیں خوش اور صحت مند بڑھنے میں مدد دیتا ہے۔"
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
