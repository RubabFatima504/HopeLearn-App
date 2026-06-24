
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class ThanksSliderScreenUrdu extends StatefulWidget {
  const ThanksSliderScreenUrdu({super.key});

  @override
  State<ThanksSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<ThanksSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/thanks_1.png",
      "text":  "ایک روشن صبح، علی خوشی بھری مسکراہٹ کے ساتھ باہر نکلا۔ آج کا دن نیک اور اچھے لمحات سے بھرپور ہونے والا تھا۔"
    },
    {
      "image": "assets/images/thanks_2.png",
      "text": "امی نے محبت سے علی کو اس کا ناشتہ دیا۔ علی نے مسکرا کر کہا، شکریہ امی۔"
    },
    {
      "image": "assets/images/thanks_3.png",
      "text": "بس ڈرائیور نے علی کے لیے دروازہ کھولا۔ علی بس میں چڑھا اور اس نے کہا، “شکریہ۔”"
    },
    {
      "image": "assets/images/thanks_4.png",
      "text":
          "اسکول میں علی کا پنسل گر گیا۔ اس کے استاد نے اس کے لیے پنسل اٹھائی، اور علی نے کہا، شکریہ استاد۔"
    },
    {
      "image": "assets/images/thanks_5.png",
      "text": "کھیل کے وقت، عمر نے اپنی گیند علی کے ساتھ شیئر کی۔ علی نے مسکرا کر کہا، شکریہ عمر۔"
    },
    {
      "image": "assets/images/thanks_6.png",
      "text":
           "بعد میں، علی دکان پر گیا۔ دکاندار نے اسے پانی دیا، اور علی نے کہا، “شکریہ۔”"
    },
    {
      "image": "assets/images/thanks_7.png",
      "text":
         "علی کی ٹوپی زمین پر گر گئی۔ ایک مہربان پڑوسی نے اسے اٹھا دیا، اور علی نے کہا، بہت شکریہ۔"
    },
    {
      "image": "assets/images/thanks_8.png",
      "text":  "لائبریری میں، لائبریرین نے علی کو ایک کہانی کی کتاب دی۔ علی نے مسکرا کر کہا، شکریہ۔"
          
    },
    {
      "image": "assets/images/thanks_9.png",
      "text": "جب بھی علی نے شکریہ کہا، لوگ بھی مسکرا دیتے تھے۔ اس کے مہربان الفاظ دوسروں کو خوشی محسوس کرواتے تھے۔"
    },
    {
      "image": "assets/images/thanks_10.png",
      "text":"علی نے سیکھا کہ شکریہ کہنا ایک چھوٹا سا لفظ ہے لیکن اسے کہنے والے کا دل بہت بڑا ہوتا ہے۔"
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
