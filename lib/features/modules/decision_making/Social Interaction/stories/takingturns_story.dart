
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class TurnsSliderScreen extends StatefulWidget {
  const TurnsSliderScreen({super.key});

  @override
  State<TurnsSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<TurnsSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/turn_1.png",
      "text":  "On a bright sunny day, Ali went to the park. The park was quiet, green, and full of fresh air. Ali felt happy and calm."
    },
    {
      "image": "assets/images/turn_2.png",
      "text": "Soon, Ali saw his friend Omar coming to the park. Omar brought a colorful ball to play with."
    },
    {
      "image": "assets/images/turn_3.png",
      "text": "Both boys wanted to play with the ball first. They were excited, but they did not know whose turn it was."
    },
    {
      "image": "assets/images/turn_4.png",
      "text":
          "Ali and Omar stopped for a moment. They knew there was a better way to play together."
    },
    {
      "image": "assets/images/turn_5.png",
      "text": "Ali had an idea. He suggested that they take turns with the ball."
    },
    {
      "image": "assets/images/turn_6.png",
      "text":
           "Omar took the first turn. Ali waited patiently and watched his friend play."
    },
    {
      "image": "assets/images/turn_7.png",
      "text":
         "When Omar finished, he gave the ball back to Ali. It was now Ali’s turn"
    },
    {
      "image": "assets/images/turn_8.png",
      "text":  "Ali played with the ball next. Omar waited kindly and cheered for his friend."
    },
    {
      "image": "assets/images/turn_9.png",
      "text": "Soon, the boys began passing the ball back and forth. Taking turns made the game even more fun."
    },
    {
      "image": "assets/images/turn_10.png",
      "text": "Ali and Omar learned that taking turns helps everyone enjoy the game. They went home happy."
    },
    {
      "image": "assets/images/turn_11.png",
      "text": "When we take turns, everyone gets a chance to play."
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
