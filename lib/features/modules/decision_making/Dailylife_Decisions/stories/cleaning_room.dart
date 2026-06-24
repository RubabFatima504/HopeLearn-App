
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class RoomSliderScreen extends StatefulWidget {
  const RoomSliderScreen({super.key});

  @override
  State<RoomSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<RoomSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/room_1.png",
      "text":
          "Ali is in his room. He is playing with his toys. He builds, moves, and enjoys his playtime. Ali is very happy."
    },
    {
      "image": "assets/images/room_2.png",
      "text": "Ali plays more and more. Toys are all around him. He is having fun. The room becomes a little messy"
    },
    {
      "image": "assets/images/room_3.png",
      "text": "Ali finishes playing. He looks around his room. Toys are everywhere. Ali is not sure what to do next."
    },
    {
      "image": "assets/images/room_4.png",
      "text":
          "Ali sees the mess. He feels a little confused. The room needs to be cleaned. Ali is thinking quietly."
    },
    {
      "image": "assets/images/room_5.png",
      "text": "Ali’s mother comes in. She sits beside him gently. She shows him the toy basket. She says it is time to clean up."
    },
    {
      "image": "assets/images/room_6.png",
      "text":
          "Mother shows Ali how to clean. She puts toys in the basket. Ali watches carefully. He learns step by step"
    },
    {
      "image": "assets/images/room_7.png",
      "text":
          "Ali starts cleaning. He picks up one toy at a time. He puts them in the basket. Ali is doing a good job"
    },
    {
      "image": "assets/images/room_8.png",
      "text":
          "Ali keeps cleaning. The room becomes tidy slowly. Toys go back to their place. Ali feels proud."
    },
    {
      "image": "assets/images/room_9.png",
      "text": "Ali finishes most of the cleaning. Only a few toys are left. The room looks neat again. Ali feels happy."
    },
    {
      "image": "assets/images/room_10.png",
      "text": "Ali has cleaned his room. Everything is in its place. Ali feels calm and proud. He learned to clean up after play."
    },
    {
      "image": "assets/images/room_11.png",
      "text": "Cleaning up after play is important. It keeps our space safe and calm. Ali learned a good habit today. Now he always cleans after playing."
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
