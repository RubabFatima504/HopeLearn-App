
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class SleepSliderScreen extends StatefulWidget {
  const SleepSliderScreen({super.key});

  @override
  State<SleepSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<SleepSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/sleep_1.png",
      "text":
          "Ali is at home in the evening. He has finished his homework. Now he is playing with his toys. Ali is feeling very happy."
    },
    {
      "image": "assets/images/sleep_2.png",
      "text": "“Time is passing slowly. It is getting late at night. Ali is still playing with his toys. He does not notice the time."
    },
    {
      "image": "assets/images/sleep_3.png",
      "text": "It is very late at night now. Ali is still awake. His body feels a little tired. But he keeps playing."
    },
    {
      "image": "assets/images/sleep_4.png",
      "text":
          "Ali goes to bed very late. The room is quiet and dark. Ali is very tired now. He falls asleep slowly."
    },
    {
      "image": "assets/images/sleep_5.png",
      "text": "It is morning now. The sun is shining. Ali tries to wake up. But he feels very tired."
    },
    {
      "image": "assets/images/sleep_6.png",
      "text":
          "“Ali could not wake up on time. He misses school today. The school bus has already left. Ali feels sad.”"
    },
    {
      "image": "assets/images/sleep_7.png",
      "text":
          "Ali sits with his mother at breakfast. He looks confused. Ali asks why he could not wake up early"
    },
    {
      "image": "assets/images/sleep_8.png",
      "text":
          "Mother explains kindly. If we sleep late, we feel tired. We cannot wake up early in the morning. Sleeping early helps us feel fresh"
    },
    {
      "image": "assets/images/sleep_9.png",
      "text": "Later, Ali goes to the park. He meets his friend there. His friend looks very happy and excited."
    },
    {
      "image": "assets/images/sleep_10.png",
      "text": "His friend tells him something special. They had a fun activity at school today. Everyone enjoyed learning and playing."
    },
    {
      "image": "assets/images/sleep_11.png",
      "text": "Ali understands something important. If he had slept early, he could go to school. He missed a fun activity today. Ali feels a little regret."
    },
    {
      "image": "assets/images/sleep_12.png",
      "text": "Ali learns a new lesson. Sleeping early is very important. It helps us wake up on time. Ali decides to sleep early every night."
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
