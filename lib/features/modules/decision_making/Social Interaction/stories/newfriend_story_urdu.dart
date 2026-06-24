
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class FriendSliderScreenUrdu extends StatefulWidget {
  const FriendSliderScreenUrdu({super.key});

  @override
  State<FriendSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<FriendSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/newfriend_1.png",
      "text":  "ایک روشن دھوپ بھری صبح، علی پارک گیا۔ اس نے خوشی سے چاروں طرف دیکھا اور ایک اچھے دن کی امید کی۔"
    },
    {
      "image": "assets/images/newfriend_2.png",
      "text": "علی گھاس پر بیٹھ گیا اور اکیلے کھیلنے لگا۔ وہ تازہ ہوا اور پرسکون پارک سے لطف اندوز ہو رہا تھا۔"
    },
    {
      "image": "assets/images/newfriend_3.png",
      "text": "تھوڑی دیر بعد، علی نے قریب ایک اور لڑکے کو دیکھا۔ اس کا نام عمر تھا، اور وہ دوستانہ لگ رہا تھا۔"
    },
    {
      "image": "assets/images/newfriend_4.png",
      "text":
          "علی ہیلو کہنا چاہتا تھا، لیکن وہ تھوڑا شرمیلا محسوس کر رہا تھا۔ اسے سمجھ نہیں آ رہی تھی کہ وہ کیا کرے۔"
    },
    {
      "image": "assets/images/newfriend_5.png",
      "text": "عمر نے نرمی سے مسکرا کر ہاتھ ہلایا۔ علی کو تھوڑی سی آسانی محسوس ہوئی۔"
    },
    {
      "image": "assets/images/newfriend_6.png",
      "text":
           "علی نے گہری سانس لی اور واپس ہاتھ ہلایا۔ پھر اس نے آہستہ سے ہیلو کہا۔"
    },
    {
      "image": "assets/images/newfriend_7.png",
      "text":
         "دونوں لڑکے بات کرنے لگے۔ وہ مسکرائے اور انہیں پتا چلا کہ دونوں کو پارک میں کھیلنا پسند ہے۔"
    },
    {
      "image": "assets/images/newfriend_8.png",
      "text":  "جلد ہی علی اور عمر نے ساتھ کھیلنا شروع کر دیا۔ وہ ہنسے اور بہت مزے کیے۔"
          
    },
    {
      "image": "assets/images/newfriend_9.png",
      "text": "کھیلنے کے بعد، دونوں لڑکے ساتھ بیٹھ گئے اور باتیں کرنے لگے۔ علی خوش تھا کہ اس نے ایک نیا دوست بنا لیا ہے۔"
    },
    {
      "image": "assets/images/newfriend_10.png",
      "text": "علی نے سیکھا کہ ہیلو کہنا دوستی کی طرف لے جا سکتا ہے۔ وہ مسکرایا، کیونکہ اب اس کا ایک نیا دوست تھا۔"
    },
    {
      "image": "assets/images/newfriend_11.png",
      "text": "مہربان ہونا، مسکرانا اور ہیلو کہنا ہمیں نئے دوست بنانے میں مدد دیتا ہے۔"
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
