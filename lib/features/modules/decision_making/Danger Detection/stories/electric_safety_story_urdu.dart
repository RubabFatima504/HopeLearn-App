
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class ElecticitySliderScreen extends StatefulWidget {
  const ElecticitySliderScreen({super.key});

  @override
  State<ElecticitySliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<ElecticitySliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/socket_1.png",
      "text":
          "“ایک روشن صبح، علی گھر میں کھیل رہا تھا۔ اس نے متجسس نظروں سے کمرے کے چاروں طرف دیکھا۔”"
    },
    {
      "image": "assets/images/socket_2.png",
      "text": "“علی نے دیوار پر ایک بجلی کا ساکٹ دیکھا۔ اسے حیرت ہوئی کہ یہ کیا ہے۔”"
    },
    {
      "image": "assets/images/socket_3.png",
      "text": "“ماما نے نرمی سے علی کو روکا۔ وہ اسے محفوظ رکھنا چاہتی تھیں۔”"
    },
    {
      "image": "assets/images/socket_4.png",
      "text":
          "“ماما نے سمجھایا کہ بجلی خطرناک ہو سکتی ہے۔ بچوں کو کبھی بھی ساکٹس یا تاروں کو نہیں چھونا چاہیے۔”"
    },
    {
      "image": "assets/images/socket_5.png",
      "text": "“انہوں نے یہ بھی سمجھایا کہ گیلے ہاتھ اور بجلی مل کر بہت خطرناک ہوتے ہیں۔”"
    },
    {
      "image": "assets/images/socket_6.png",
      "text":
          "“بعد میں، علی نے ایک تار دیکھی۔ اسے اصول یاد آیا اور وہ اس سے دور رہا۔”"
    },
    {
      "image": "assets/images/socket_7.png",
      "text":
          "“جب عمر ملنے آیا، تو علی نے اسے بھی حفاظتی اصول سکھائے۔”"
    },
    {
      "image": "assets/images/socket_8.png",
      "text":
          "“علی نے عمر سے کہا: “کبھی بھی ساکٹس، تاروں یا پلگ کو مت چھونا۔ مدد کے لیے کسی بڑے سے پوچھو۔””"
    },
    {
      "image": "assets/images/socket_9.png",
      "text": "“علی اور عمر نے سیکھا کہ حفاظتی اصول سب کو محفوظ رکھتے ہیں۔”"
    },
    {
      "image": "assets/images/socket_10.png",
      "text": "علی نے بجلی کی حفاظت کے بارے میں سیکھا اور اسے دوسروں کے ساتھ شیئر کیا۔”"
    },
    {
      "image": "assets/images/socket_11.png",
      "text": "“ساکٹس، پلگ اور تاروں سے دور رہو۔ کبھی بھی بجلی کو مت چھونا۔ مدد کے لیے کسی بڑے سے پوچھو۔”"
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
