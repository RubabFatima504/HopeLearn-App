
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class FriendSliderScreen extends StatefulWidget {
  const FriendSliderScreen({super.key});

  @override
  State<FriendSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<FriendSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/newfriend_1.png",
      "text":  "On a bright sunny morning, Ali went to the park. He looked around happily and hoped to have a fun day."
    },
    {
      "image": "assets/images/newfriend_2.png",
      "text": "Ali sat on the grass and started playing by himself. He enjoyed the fresh air and the quiet park."
    },
    {
      "image": "assets/images/newfriend_3.png",
      "text": "After a little while, Ali noticed another boy nearby. His name was Omar, and he looked friendly."
    },
    {
      "image": "assets/images/newfriend_4.png",
      "text":
          "Ali wanted to say hello, but he felt a little shy. He was not sure what to do."
    },
    {
      "image": "assets/images/newfriend_5.png",
      "text": "Omar smiled kindly and waved hello. Ali felt a little more comfortable."
    },
    {
      "image": "assets/images/newfriend_6.png",
      "text":
           "Ali took a deep breath and waved back. Then he softly said hello."
    },
    {
      "image": "assets/images/newfriend_7.png",
      "text":
         "The two boys began talking. They smiled and learned they both liked playing in the park."
    },
    {
      "image": "assets/images/newfriend_8.png",
      "text":  "Soon, Ali and Omar started playing together. They laughed and had lots of fun."
          
    },
    {
      "image": "assets/images/newfriend_9.png",
      "text": "After playing, the boys sat together and talked. Ali was happy he had made a new friend."
    },
    {
      "image": "assets/images/newfriend_10.png",
      "text": "Ali learned that saying hello can lead to friendship. He smiled, because now he had a new friend."
    },
    {
      "image": "assets/images/newfriend_11.png",
      "text": "Being kind, smiling, and saying hello can help us make new friends."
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
