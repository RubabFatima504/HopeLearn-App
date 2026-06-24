
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class PatienceSliderScreenUrdu extends StatefulWidget {
  const PatienceSliderScreenUrdu({super.key});

  @override
  State<PatienceSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<PatienceSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  // final List<Map<String, String>> slides = [
  //   {
  //     "image": "assets/images/slide_1.png",
  //     "text":
  //         "One sunny morning, Ali went to the park. He was excited to play and have fun."
  //   },
  //   {
  //     "image": "assets/images/slide_2.png",
  //     "text": "Ali saw a big red slide. It looked so fun, and he wanted to go right away."
  //   },
  //   {
  //     "image": "assets/images/slide_3.png",
  //     "text": "But when Ali reached the slide, he saw many children already waiting in line."
  //   },  
  //   {
  //     "image": "assets/images/slide_4.png",
  //     "text":
  //         "Ali wanted to go first, but then he remembered that everyone deserves a turn."
  //   },
  //   {
  //     "image": "assets/images/slide_5.png",
  //     "text": "So Ali went to the end of the line and waited patiently for his turn."
  //   },
  //   {
  //     "image": "assets/images/slide_6.png",
  //     "text":
  //         "Ali waited calmly. He watched others play and stayed patient."
  //   },
  //   {
  //     "image": "assets/images/slide_7.png",
  //     "text":
  //         "While waiting, Ali helped another child. Waiting gave him time to be kind."
  //   },
  //   {
  //     "image": "assets/images/slide_8.png",
  //     "text":
  //         "Soon, it was Ali’s turn at last. Waiting patiently made the moment feel even better."
  //   },
  //   {
  //     "image": "assets/images/slide_9.png",
  //     "text":
  //         "Wheee! Ali slid down with a big happy laugh."
  //   },
  //   {
  //     "image": "assets/images/slide_10.png",
  //     "text":
  //         "Ali smiled and said, “When we wait patiently, everyone gets a fair turn, and playtime stays happy.”"
  //   },
  //   {
  //     "image": "assets/images/slide_11.png",
  //     "text":
  //         "“Being patient helps us stay calm, kind, and fair to others.”"
  //   },
  // ];

  final List<Map<String, String>> slides = [
  {
    "image": "assets/images/slide_1.png",
    "text":
        "ایک دھوپ بھری صبح علی پارک گیا۔ وہ کھیلنے اور مزے کرنے کے لیے بہت پرجوش تھا۔"
  },
  {
    "image": "assets/images/slide_2.png",
    "text": "علی نے ایک بڑا سرخ سلائیڈ دیکھا۔ وہ بہت مزے دار لگ رہا تھا، اور وہ فوراً جانا چاہتا تھا۔"
  },
  {
    "image": "assets/images/slide_3.png",
    "text":
        "لیکن جب علی سلائیڈ کے پاس پہنچا تو اس نے دیکھا کہ بہت سے بچے پہلے ہی لائن میں انتظار کر رہے تھے۔"
  },
  {
    "image": "assets/images/slide_4.png",
    "text":
        "علی پہلے جانا چاہتا تھا، لیکن پھر اسے یاد آیا کہ ہر کسی کو اپنی باری ملنی چاہیے۔"
  },
  {
    "image": "assets/images/slide_5.png",
    "text": "اس لیے علی لائن کے آخر میں جا کر صبر سے اپنی باری کا انتظار کرنے لگا۔"
  },
  {
    "image": "assets/images/slide_6.png",
    "text":
        "علی خاموشی سے انتظار کرتا رہا۔ وہ دوسروں کو کھیلتے دیکھتا رہا اور صبر سے بیٹھا رہا۔"
  },
  {
    "image": "assets/images/slide_7.png",
    "text":
        "انتظار کے دوران، علی نے ایک اور بچے کی مدد کی۔ انتظار نے اسے اچھا اور مہربان بننے کا وقت دیا۔"
  },
  {
    "image": "assets/images/slide_8.png",
    "text":
        "آخرکار علی کی باری آ گئی۔ صبر سے انتظار کرنے کی وجہ سے وہ لمحہ اور بھی خوبصورت لگ رہا تھا۔"
  },
  {
    "image": "assets/images/slide_9.png",
    "text": "واہ! علی خوشی سے ہنستے ہوئے سلائیڈ سے نیچے آیا۔"
  },
  {
    "image": "assets/images/slide_10.png",
    "text":
        "علی مسکرایا اور بولا، “جب ہم صبر سے انتظار کرتے ہیں تو سب کو انصاف کے ساتھ باری ملتی ہے اور کھیل کا وقت خوشگوار رہتا ہے۔”"
  },
  {
    "image": "assets/images/slide_11.png",
    "text":
        "“صبر کرنا ہمیں پرسکون، مہربان اور دوسروں کے ساتھ انصاف کرنے والا بناتا ہے۔”"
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
