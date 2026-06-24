
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class NoSliderScreenUrdu extends StatefulWidget {
  const NoSliderScreenUrdu({super.key});

  @override
  State<NoSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<NoSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/no_1.png",
      "text":
          "ایک روشن صبح، علی جوش و خروش کے ساتھ جاگا۔ وہ کچھ مزے دار کرنا چاہتا تھا۔"
    },
    {
      "image": "assets/images/no_2.png",
      "text": "علی ناشتے سے پہلے آئس کریم کھانا چاہتا تھا۔ اس نے فوراً امی سے مانگ لی۔"
    },
    {
      "image": "assets/images/no_3.png",
      "text": "امی نرمی سے مسکرائیں اور بولیں نہیں علی، پہلے ہم ناشتہ کریں گے۔"
    },  
    {
      "image": "assets/images/no_4.png",
      "text":
          "علی اداس ہو گیا۔ وہ واقعی ابھی آئس کریم کھانا چاہتا تھا۔"
    },
    {
      "image": "assets/images/no_5.png",
      "text": "علی کو یاد آیا کہ اسے پُرسکون رہنا ہے۔ اس نے ایک گہری سانس لی اور اپنے جذبات کو آہستہ کر لیا۔"
    },
    {
      "image": "assets/images/no_6.png",
      "text":
          "امی نے سمجھایا ناشتہ تمہارے جسم کو مضبوط بناتا ہے۔ آئس کریم بعد میں کھائی جا سکتی ہے۔"
    },
    {
      "image": "assets/images/no_7.png",
      "text":
          "علی نے بات سمجھ لی۔ اس نے انکار کو قبول کیا اور ناشتہ کرنے کے لیے بیٹھ گیا۔"
    },
    {
      "image": "assets/images/no_8.png",
      "text":
          "جلد ہی علی خوشی خوشی کھانا کھانے لگا۔ اسے فخر محسوس ہوا کہ وہ پُرسکون رہا۔"
    },
    {
      "image": "assets/images/no_9.png",
      "text":
          "شام کو امی نے علی کو آئس کریم کا ایک چھوٹا سا پیالہ دیا۔ انتظار کرنے سے یہ اور بھی مزیدار لگنے لگی"
    },
    {
      "image": "assets/images/no_10.png",
      "text":
          "علی مسکرایا اور بولا،کبھی کبھی 'نہیں' کا مطلب 'ابھی نہیں' ہوتا ہے۔ پُرسکون رہنے سے ہمیں سمجھنے میں مدد ملتی ہے"
    },
    {
      "image": "assets/images/no_11.png",
      "text":
          "جب کوئی 'نہیں' کہتا ہے تو ہم پُرسکون رہ سکتے ہیں، سن سکتے ہیں، اور اچھا فیصلہ کر سکتے ہیں"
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
