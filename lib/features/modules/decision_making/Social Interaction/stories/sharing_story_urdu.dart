
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class ShareSliderScreenUrdu extends StatefulWidget {
  const ShareSliderScreenUrdu({super.key});

  @override
  State<ShareSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<ShareSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/share_1.png",
      "text":  "ایک روشن دھوپ والے دن، علی پارک گیا۔ پارک پرسکون، ہرا بھرا اور تازہ ہوا سے بھرا ہوا تھا۔ علی خوش اور پُرسکون محسوس کر رہا تھا۔"
    },
    {
      "image": "assets/images/share_2.png",
      "text": "علی نرم گھاس پر بیٹھ گیا اور اپنی پسندیدہ سرخ گاڑی سے کھیلنے لگا۔ وہ گاڑی کو آہستہ آہستہ چلاتا رہا اور اکیلے کھیلنے کا لطف اٹھاتا رہا۔"
    },
    {
      "image": "assets/images/share_3.png",
      "text": "کچھ دیر بعد، سارہ نامی ایک لڑکی پارک میں آئی۔ اس نے علی کو کھیلتے ہوئے دیکھا اور نرمی سے مسکراتے ہوئے اس کی طرف چل پڑی۔"
    },
    {
      "image": "assets/images/share_4.png",
      "text":
          "سارہ نے ادب سے پوچھا کہ کیا وہ سرخ گاڑی سے کھیل سکتی ہے۔ علی نے اس کی طرف دیکھا لیکن اسے سمجھ نہیں آیا کہ وہ کیا کرے۔"
    },
    {
      "image": "assets/images/share_5.png",
      "text": "علی نے اپنا کھلونا مضبوطی سے پکڑ لیا اور خود کو غیر یقینی محسوس کیا۔ وہ ابھی اسے بانٹنے کے لیے تیار نہیں تھا، اور تھوڑا الجھن میں تھا۔"
    },
    {
      "image": "assets/images/share_6.png",
      "text":
           "علی کی امی قریب آئیں اور نرمی سے بات کی۔ انہوں نے اسے بتایا کہ بانٹنے سے دوسروں کو خوشی ملتی ہے اور ہمیں دوست بنانے میں مدد ملتی ہے۔"
    },
    {
      "image": "assets/images/share_7.png",
      "text":
         "علی نے سارہ کی طرف دیکھا اور پھر اپنے کھلونے کی طرف۔ اس نے اپنی امی کی بات کے بارے میں غور سے سوچا۔"
    },
    {
      "image": "assets/images/share_8.png",
      "text":  "سوچنے کے بعد، علی مسکرایا اور سرخ گاڑی سارہ کو دے دی۔ سارہ بہت خوش ہوئی اور اس نے اس کا شکریہ ادا کیا۔"
          
    },
    {
      "image": "assets/images/share_9.png",
      "text": "سارہ نے کچھ دیر گاڑی سے کھیلا اور پھر اسے واپس علی کو دے دیا۔ وہ دونوں باری باری کھیلنے لگے اور ساتھ کھیلنے کا لطف اٹھانے لگے۔"
    },
    {
      "image": "assets/images/share_10.png",
      "text": "علی اور سارہ خوشی سے ساتھ کھیلنے لگے۔ علی نے سیکھا کہ بانٹنے سے سب کو اچھا لگتا ہے اور نئے دوست بنانے میں مدد ملتی ہے۔"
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
