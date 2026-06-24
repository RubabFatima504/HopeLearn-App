
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class ImageSliderScreen extends StatefulWidget {
  const ImageSliderScreen({super.key});

  @override
  State<ImageSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<ImageSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/sharp_1.png",
      "text":
          "ایک زمانے میں ایک چھوٹا سا لڑکا تھا جس کا نام علی تھا۔علی پانچ سال کا تھا اور اسے اپنے رنگ برنگے بلاکس سے کھیلنا بہت پسند تھا۔ہر دن گھر میں گرم، محفوظ اور خوشیوں سے بھرا ہوتا تھا۔علی کی دنیا چھوٹی تھی… لیکن بہت خوش تھی۔"
    },
    {
      "image": "assets/images/sharp_2.png",
      "text": "ایک دھوپ بھری صبح، علی کچن میں گیا۔ایک چمکدار چیز نے اس کی نظر کھینچ لی۔ وہ میز پر پڑی تھی… خاموش اور ساکت۔علی کو تجسس ہوا اور وہ آہستہ آہستہ قریب جانے لگا۔لیکن اب کچھ اہم ہونے والا تھا۔"
    },
    {
      "image": "assets/images/sharp_3.png",
      "text": "علی چلتے چلتے رک گیا۔اسے اپنی ماما کی بات یاد آ گئی۔محفوظ ہاتھ مجھے محفوظ رکھتے ہیں۔”علی نے چمکدار چیز کو غور سے دیکھا…اور اسے نہ چھونے کا فیصلہ کیا۔"
    },
    {
      "image": "assets/images/sharp_4.png",
      "text":
          "علی نے ایک قدم پیچھے ہٹ کر آہستہ سے پکارا، “ماما…” اس کی آواز چھوٹی تھی، لیکن اہم تھی۔اس کی ماما جلدی سے آئیں اور اس کے پاس بیٹھ گئیں۔علی نے انہیں میز پر پڑی چمکدار چیز دکھائی۔اس نے مدد مانگ کر صحیح کام کیا۔"
    },
    {
      "image": "assets/images/sharp_5.png",
      "text": "اس کی ماما مسکرائیں اور نرمی سے بولیں:“کچھ چیزیں بچوں کے لیے نہیں ہوتیں، علی۔تیز چیزیں ہمیں نقصان پہنچا سکتی ہیں۔اسی لیے ہم محفوظ رہتے ہیں اور مدد مانگتے ہیں۔”علی نے غور سے سنا اور سر ہلایا۔"
    },
    {
      "image": "assets/images/sharp_6.png",
      "text":
          "جلد ہی، تیز چیز کو محفوظ طریقے سے رکھ دیا گیا۔علی کی ماما اس کے پسندیدہ کھلونے لے آئیں۔رنگ برنگے بلاکس، نرم ٹیڈی بیئرز، اور چمکدار کریونز۔علی دوبارہ مسکرایا… وہ خود کو محفوظ، خوش اور فخر محسوس کر رہا تھا۔اس نے آج ایک بہت اہم بات سیکھ لی تھی۔"
    },
    {
      "image": "assets/images/sharp_7.png",
      "text":
          "رات کو، علی اپنے بستر پر لیٹا ہوا تھا اور پُرسکون محسوس کر رہا تھا۔کمرہ خاموش اور گرم تھا۔علی نے آج جو کچھ سیکھا تھا اس کے بارے میں سوچا۔اس نے آہستہ سے خود سے کہا:“محفوظ ہاتھ مجھے محفوظ رکھتے ہیں۔”اور آہستہ آہستہ وہ پرسکون دل کے ساتھ سو گیا۔"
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
