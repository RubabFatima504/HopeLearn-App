
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class FoodSliderScreen extends StatefulWidget {
  const FoodSliderScreen({super.key});

  @override
  State<FoodSliderScreen> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<FoodSliderScreen> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/food_1.png",
      "text":
          "Ali wakes up in the morning. He goes to the kitchen. On the table, he sees two choices. Healthy fruits… and junk food."
    },
    {
      "image": "assets/images/food_2.png",
      "text": "Ali looks at both foods. The chips look shiny and exciting. The fruits look fresh and colorful.Ali is not sure what to choose"
    },
    {
      "image": "assets/images/food_3.png",
      "text": "Ali chooses the chips and candy. He eats them happily. They taste sweet and crunchy.Ali feels excited."
    },
    {
      "image": "assets/images/food_4.png",
      "text":
          "After some time, Ali feels tired. His body feels slow. He does not feel like playing. Ali sits quietly"
    },
    {
      "image": "assets/images/food_5.png",
      "text": "Ali’s mother comes in. She sits beside him gently. She asks how he is feeling. She shows him healthy food and explains kindly."
    },
    {
      "image": "assets/images/food_6.png",
      "text":
          "Fruits give energy and strength. Junk food does not help the body grow. Ali listens carefully."
    },
    {
      "image": "assets/images/food_7.png",
      "text":
          "Ali tries a piece of apple. Then he eats a banana. The taste feels fresh and nice. Ali starts to feel better."
    },
    {
      "image": "assets/images/food_8.png",
      "text":
          "Ali feels his energy coming back. He stands up slowly. He feels active again. Ali starts to smile."
    },
    {
      "image": "assets/images/food_9.png",
      "text": "Ali plays with his toys. He feels strong and happy. He moves and enjoys his playtime. Healthy food gives him energy."
    },
    {
      "image": "assets/images/food_10.png",
      "text": "Ali goes to the kitchen again. This time, he chooses fruits. He smiles with confidence. He made a healthy choice."
    },
    {
      "image": "assets/images/food_11.png",
      "text": "Healthy food keeps our body strong. It gives us energy to play and learn. Choosing healthy food helps us grow happy and healthy."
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
