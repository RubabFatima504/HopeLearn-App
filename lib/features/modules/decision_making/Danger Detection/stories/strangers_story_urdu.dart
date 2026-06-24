
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class StrangerSliderScreen extends StatefulWidget {
  const StrangerSliderScreen({super.key});

  @override
  State<StrangerSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<StrangerSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/stranger_1.png",
      "text":
          "“ایک دھوپ والے دن، علی ماما کے ساتھ پارک گیا۔ وہ خوش تھا اور کھیلنے کے لیے تیار تھا۔”"
    },
    {
      "image": "assets/images/stranger_2.png",
      "text": "“علی قریب ہی کھیل رہا تھا جبکہ ماما بینچ پر بیٹھ کر اسے دیکھ رہی تھیں۔”"
    },
    {
      "image": "assets/images/stranger_3.png",
      "text": "“جلد ہی، ایک اجنبی شخص علی کے قریب آیا۔ علی اسے نہیں جانتا تھا۔”"
    },
    {
      "image": "assets/images/stranger_4.png",
      "text":
          "“اجنبی نے علی سے بات کرنے کی کوشش کی۔ علی کو یاد آیا کہ اسے ان لوگوں کے ساتھ محتاط رہنا چاہیے جنہیں وہ نہیں جانتا۔”"
    },
    {
      "image": "assets/images/stranger_5.png",
      "text": "“علی کو ماما کا اصول یاد آیا: کبھی بھی اجنبیوں کے ساتھ نہ جاؤ اور ہمیشہ کسی قابلِ اعتماد بڑے کے قریب رہو۔”"
    },
    {
      "image": "assets/images/stranger_6.png",
      "text":
          "“علی نے صحیح کام کیا۔ وہ سیدھا ماما کے پاس چلا گیا۔”"
    },
    {
      "image": "assets/images/stranger_7.png",
      "text":
          "“ماما نے علی کی مدد کی اور اجنبی سے بات کی۔ علی ان کے ساتھ محفوظ رہا۔””"
    },
    {
      "image": "assets/images/stranger_8.png",
      "text":
          "“ماما نے سمجھایا کہ اگر کوئی اجنبی اس سے بات کرے تو اسے فوراً کسی قابلِ اعتماد بڑے کے پاس جانا چاہیے۔”"
    },
    {
      "image": "assets/images/stranger_9.png",
      "text": "“علی کو فخر محسوس ہوا کیونکہ اس نے محفوظ فیصلہ کیا تھا۔”"
    },
    {
      "image": "assets/images/stranger_10.png",
      "text": "“علی نے سیکھا کہ قابلِ اعتماد بڑوں کے قریب رہنا اسے محفوظ رکھتا ہے”"
    },
    {
      "image": "assets/images/stranger_11.png",
      "text": "“اگر کوئی اجنبی تم سے بات کرے تو پرسکون رہو، “نہیں” کہو، اور فوراً کسی قابلِ اعتماد بڑے کے پاس چلے جاؤ۔”"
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
