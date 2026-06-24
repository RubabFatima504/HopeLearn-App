
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class TurnsSliderScreenUrdu extends StatefulWidget {
  const TurnsSliderScreenUrdu({super.key});

  @override
  State<TurnsSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<TurnsSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/turn_1.png",
      "text":  "ایک روشن دھوپ والے دن، علی پارک گیا۔ پارک پرسکون، ہرا بھرا اور تازہ ہوا سے بھرا ہوا تھا۔ علی خوش اور پُرسکون محسوس کر رہا تھا۔"
    },
    {
      "image": "assets/images/turn_2.png",
      "text": "جلد ہی علی نے اپنے دوست عمر کو پارک میں آتے دیکھا۔ عمر کھیلنے کے لیے ایک رنگ برنگی گیند لایا تھا۔"
    },
    {
      "image": "assets/images/turn_3.png",
      "text": "دونوں لڑکے پہلے گیند سے کھیلنا چاہتے تھے۔ وہ بہت پرجوش تھے، لیکن انہیں معلوم نہیں تھا کہ کس کی باری ہے۔"
    },
    {
      "image": "assets/images/turn_4.png",
      "text":
          "علی اور عمر نے ایک لمحے کے لیے رک کر سوچا۔ وہ جانتے تھے کہ ساتھ کھیلنے کا کوئی بہتر طریقہ ہو سکتا ہے۔"
    },
    {
      "image": "assets/images/turn_5.png",
      "text": "علی کے ذہن میں ایک خیال آیا۔ اس نے تجویز دی کہ وہ دونوں باری باری گیند سے کھیلیں۔"
    },
    {
      "image": "assets/images/turn_6.png",
      "text":
           "عمر نے پہلی باری لی۔ علی صبر سے انتظار کرتا رہا اور اپنے دوست کو کھیلتے ہوئے دیکھتا رہا۔"
    },
    {
      "image": "assets/images/turn_7.png",
      "text":
         "جب عمر نے کھیل مکمل کیا، تو اس نے گیند واپس علی کو دے دی۔ اب علی کی باری تھی۔"
    },
    {
      "image": "assets/images/turn_8.png",
      "text":  "علی نے اگلی باری میں گیند سے کھیلا۔ عمر نرمی سے انتظار کرتا رہا اور اپنے دوست کی حوصلہ افزائی کرتا رہا۔"
    },
    {
      "image": "assets/images/turn_9.png",
      "text": "جلد ہی دونوں لڑکے ایک دوسرے کو گیند پاس کرنے لگے۔ باری باری کھیلنے سے کھیل اور بھی زیادہ مزے دار ہو گیا۔"
    },
    {
      "image": "assets/images/turn_10.png",
      "text": "علی اور عمر نے سیکھا کہ باری باری کھیلنے سے سب کو کھیل کا لطف آتا ہے۔ وہ خوشی سے گھر چلے گئے۔"
    },
    {
      "image": "assets/images/turn_11.png",
      "text": "جب ہم باری باری کھیلتے ہیں تو سب کو کھیلنے کا موقع ملتا ہے۔"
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
      skillName: 'Social Interaction',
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
