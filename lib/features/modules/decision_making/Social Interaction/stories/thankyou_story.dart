
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class ThanksSliderScreen extends StatefulWidget {
  const ThanksSliderScreen({super.key});

  @override
  State<ThanksSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<ThanksSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/thanks_1.png",
      "text":  "One bright morning, Ali stepped outside with a happy smile. Today would be full of kind moments."
    },
    {
      "image": "assets/images/thanks_2.png",
      "text": "Mama gave Ali his breakfast with love. Ali smiled and said, ‘Thank you, Mama.’"
    },
    {
      "image": "assets/images/thanks_3.png",
      "text": "The bus driver opened the door for Ali. Ali climbed aboard and said, ‘Thank you.’"
    },
    {
      "image": "assets/images/thanks_4.png",
      "text":
          "At school, Ali dropped his pencil. His teacher picked it up for him, and Ali said, ‘Thank you, Teacher.’"
    },
    {
      "image": "assets/images/thanks_5.png",
      "text": "During playtime, Omar shared his ball with Ali. Ali smiled and said, ‘Thank you, Omar.’"
    },
    {
      "image": "assets/images/thanks_6.png",
      "text":
           "Later, Ali visited the shop. The shopkeeper gave him water, and Ali said, ‘Thank you.’"
    },
    {
      "image": "assets/images/thanks_7.png",
      "text":
         "Ali’s cap fell on the ground. A kind neighbor picked it up, and Ali said, ‘Thank you very much.’"
    },
    {
      "image": "assets/images/thanks_8.png",
      "text":  "At the library, the librarian gave Ali a storybook. Ali smiled and said, ‘Thank you.’"
          
    },
    {
      "image": "assets/images/thanks_9.png",
      "text": "Every time Ali said thank you, people smiled back. His kind words made others feel happy"
    },
    {
      "image": "assets/images/thanks_10.png",
      "text": "Ali learned that saying thank you is a small word with a big heart."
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
    await _tts.setLanguage("en-US");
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
