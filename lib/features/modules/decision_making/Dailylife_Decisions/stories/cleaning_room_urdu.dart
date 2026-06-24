
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class RoomSliderScreenUrdu extends StatefulWidget {
  const RoomSliderScreenUrdu({super.key});

  @override
  State<RoomSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<RoomSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/room_1.png",
      "text":
          "علی اپنے کمرے میں ہے۔ وہ اپنے کھلونوں سے کھیل رہا ہے۔ وہ چیزیں بناتا ہے، انہیں حرکت دیتا ہے اور اپنے کھیل کے وقت سے لطف اندوز ہوتا ہے۔ علی بہت خوش ہے۔"
    },
    {
      "image": "assets/images/room_2.png",
      "text": "علی مزید کھیلتا جاتا ہے۔ اس کے کھلونے ہر طرف پھیل جاتے ہیں۔ وہ بہت مزے کر رہا ہے۔ کمرہ تھوڑا سا بکھر جاتا ہے۔"
    },
    {
      "image": "assets/images/room_3.png",
      "text": "علی کھیلنا ختم کرتا ہے۔ وہ اپنے کمرے میں چاروں طرف دیکھتا ہے۔ کھلونے ہر جگہ پڑے ہوتے ہیں۔ علی کو سمجھ نہیں آ رہا کہ اب کیا کرے۔"
    },
    {
      "image": "assets/images/room_4.png",
      "text":
          "علی گندھی ہوئی چیزیں دیکھتا ہے۔ وہ تھوڑا سا الجھن محسوس کرتا ہے۔ کمرے کو صاف کرنے کی ضرورت ہے۔ علی خاموشی سے سوچ رہا ہے۔"
    },
    {
      "image": "assets/images/room_5.png",
      "text": "علی کی ماما کمرے میں آتی ہیں۔ وہ نرمی سے اس کے پاس بیٹھتی ہیں۔ وہ اسے کھلونوں کی ٹوکری دکھاتی ہیں اور کہتی ہیں کہ اب کھلونے سمیٹنے کا وقت ہے۔"
    },
    {
      "image": "assets/images/room_6.png",
      "text":
          "ماما علی کو دکھاتی ہیں کہ صفائی کیسے کرنی ہے۔ وہ کھلونے ٹوکری میں رکھتی ہیں۔ علی غور سے دیکھتا ہے۔ وہ قدم بہ قدم سیکھ رہا ہے۔"
    },
    {
      "image": "assets/images/room_7.png",
      "text":
          "علی صفائی شروع کرتا ہے۔ وہ ایک ایک کھلونا اٹھاتا ہے۔ پھر انہیں ٹوکری میں رکھتا ہے۔ علی اچھا کام کر رہا ہے۔"
    },
    {
      "image": "assets/images/room_8.png",
      "text":
          "علی صفائی کرتا رہتا ہے۔ کمرہ آہستہ آہستہ صاف ہونے لگتا ہے۔ کھلونے اپنی جگہ پر واپس چلے جاتے ہیں۔ علی خود پر فخر محسوس کرتا ہے۔"
    },
    {
      "image": "assets/images/room_9.png",
      "text": "علی نے زیادہ تر صفائی مکمل کر لی۔ اب صرف چند کھلونے باقی ہیں۔ کمرہ دوبارہ صاف اور ترتیب میں نظر آ رہا ہے۔ علی خوش محسوس کرتا ہے۔"
    },
    {
      "image": "assets/images/room_10.png",
      "text": "علی نے اپنا کمرہ صاف کر لیا ہے۔ سب چیزیں اپنی جگہ پر ہیں۔ علی پرسکون اور فخر محسوس کرتا ہے۔ اس نے سیکھا کہ کھیلنے کے بعد صفائی کرنی چاہیے۔"
    },
    {
      "image": "assets/images/room_11.png",
      "text": "کھیلنے کے بعد صفائی کرنا بہت ضروری ہے۔ اس سے ہمارا جگہ صاف، محفوظ اور پرسکون رہتا ہے۔ علی نے آج ایک اچھی عادت سیکھی۔ اب وہ ہمیشہ کھیلنے کے بعد صفائی کرتا ہے۔"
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
