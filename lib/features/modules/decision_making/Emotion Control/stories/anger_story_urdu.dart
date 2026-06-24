
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_tts/flutter_tts.dart';

// class AngerSliderScreen extends StatefulWidget {
//   const AngerSliderScreen({super.key});

//   @override
//   State<AngerSliderScreen> createState() => _ImageSliderScreenState();
// }

// class _ImageSliderScreenState extends State<AngerSliderScreen> {
//   final PageController _pageController = PageController();
//   final FlutterTts _tts = FlutterTts();

//   int currentIndex = 0;

//   final List<Map<String, String>> slides = [
//     {
//       "image": "assets/images/anger_1.png",
//       "text":
//           "Ali loved his bright red toy car very much. He smiled happily as he rolled it across the soft play mat."
//     },
//     {
//       "image": "assets/images/anger_2.png",
//       "text": "It was playtime, and all the children were playing together. Ali carefully played with his favorite toy car near his friends."
//     },
//     {
//       "image": "assets/images/anger_3.png",
//       "text": "Suddenly, another child accidentally stepped on Ali’s toy car. Crack! One wheel came loose, and the toy was broken."
//     },  
//     {
//       "image": "assets/images/anger_4.png",
//       "text":
//           "Ali felt very angry. His face became red, and he wanted to shout and cry."
//     },
//     {
//       "image": "assets/images/anger_5.png",
//       "text": "But Ali remembered to stop and take deep breaths. Slowly, his angry feelings began to calm down."
//     },
//     {
//       "image": "assets/images/anger_6.png",
//       "text":
//           "The child looked worried and said, “I am sorry, Ali. I did not mean to break your toy.”"
//     },
//     {
//       "image": "assets/images/anger_7.png",
//       "text":
//           "The teacher kindly helped fix the toy car. It was not perfect, but it could roll again."
//     },
//      {
//       "image": "assets/images/anger_8.png",
//       "text":
//           "Ali spoke kindly to the children. “If we shout in anger, friendship can break too.”"
//     },
//      {
//       "image": "assets/images/anger_9.png",
//       "text":
//           "Then Ali smiled and said, “Toys can break, but friendship is more important.”"
//     },
//      {
//       "image": "assets/images/anger_10.png",
//       "text":
//           "Soon everyone was happy again. Ali played with his friends and remembered to choose kindness over anger."
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();

//     // 🔥 Force landscape mode
//     SystemChrome.setPreferredOrientations([
//       DeviceOrientation.landscapeLeft,
//       DeviceOrientation.landscapeRight,
//     ]);

//     _initTts();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _speak(slides[0]["text"]!);
//     });
//   }

//   Future<void> _initTts() async {
//     await _tts.setLanguage("ur-PAK");
//     await _tts.setSpeechRate(0.45);
//     await _tts.setVolume(1.0);
//     await _tts.setPitch(1.1);
//   }

//   Future<void> _speak(String text) async {
//     await _tts.stop();
//     await Future.delayed(const Duration(milliseconds: 200));
//     await _tts.speak(text);
//   }

//   void _onPageChanged(int index) {
//     setState(() {
//       currentIndex = index;
//     });

//     _speak(slides[index]["text"]!);
//   }

//   void _nextPage() {
//     if (currentIndex < slides.length - 1) {
//       _pageController.nextPage(
//         duration: const Duration(milliseconds: 400),
//         curve: Curves.easeInOut,
//       );
//     }
//   }

//   @override
//   void dispose() {
//     SystemChrome.setPreferredOrientations([
//         DeviceOrientation.landscapeLeft,
//       DeviceOrientation.landscapeRight,
//     ]);

//     _pageController.dispose();
//     _tts.stop();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,

//       body: Stack(
//         children: [
//           // 📖 SLIDER
//           PageView.builder(
//             controller: _pageController,
//             onPageChanged: _onPageChanged,
//             itemCount: slides.length,
//             itemBuilder: (context, index) {
//               return Stack(
//                 fit: StackFit.expand,
//                 children: [
//                   Image.asset(
//                     slides[index]["image"]!,
//                     fit: BoxFit.cover,
//                   ),

//                   Container(
//                     color: Colors.black.withOpacity(0.35),
//                   ),

//                   Align(
//                     alignment: Alignment.bottomCenter,
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Text(
//                         slides[index]["text"]!,
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           shadows: [
//                             Shadow(
//                               blurRadius: 8,
//                               color: Colors.black,
//                               offset: Offset(2, 2),
//                             )
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),

//           // 🔙 BACK BUTTON (NEW ADDITION)
//           Positioned(
//             top: 40,
//             left: 15,
//             child: SafeArea(
//               child: GestureDetector(
//                 onTap: () {
//                   Navigator.pop(context);
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.8),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.arrow_back_ios_new,
//                     size: 18,
//                     color: Colors.black,
//                   ),
//                 ),
//               ),
//             ),
//           ),

//           // 👉 NEXT ARROW BUTTON
//           Positioned(
//             right: 20,
//             bottom: 160,
//             child: FloatingActionButton(
//               backgroundColor: const Color.fromARGB(216, 206, 192, 192),
//               onPressed: _nextPage,
//               child: const Icon(
//                 Icons.arrow_forward_ios,
//                 color: Colors.black,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';

class AngerSliderScreenUrdu extends StatefulWidget {
  const AngerSliderScreenUrdu({super.key});

  @override
  State<AngerSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<AngerSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/anger_1.png",
      "text":
          "علی کو اپنی چمکیلی سرخ کھلونا کار بہت پسند تھی۔ وہ خوشی سے مسکراتے ہوئے اسے نرم کھیلنے والی چٹائی پر چلا رہا تھا۔"
    },
    {
      "image": "assets/images/anger_2.png",
      "text":
          "یہ کھیلنے کا وقت تھا، اور تمام بچے ایک ساتھ کھیل رہے تھے۔ علی اپنے دوستوں کے قریب احتیاط سے اپنی پسندیدہ کھلونا کار کے ساتھ کھیل رہا تھا۔"
    },
    {
      "image": "assets/images/anger_3.png",
      "text":
          "اچانک ایک اور بچے کا پاؤں غلطی سے علی کی کھلونا کار پر آ گیا۔ کراک! ایک پہیہ ٹوٹ گیا اور کھلونا خراب ہو گیا۔"
    },
    {
      "image": "assets/images/anger_4.png",
      "text":
          "علی کو بہت غصہ آیا۔ اس کا چہرہ سرخ ہو گیا اور وہ چیخنا اور رونا چاہتا تھا۔"
    },
    {
      "image": "assets/images/anger_5.png",
      "text":
          "لیکن علی نے یاد رکھا کہ رک کر گہری سانسیں لینی ہیں۔ آہستہ آہستہ اس کا غصہ کم ہونے لگا۔"
    },
    {
      "image": "assets/images/anger_6.png",
      "text":
          "وہ بچہ پریشان ہو کر بولا، “مجھے معاف کر دو علی، میرا مطلب تمہارا کھلونا توڑنا نہیں تھا۔”"
    },
    {
      "image": "assets/images/anger_7.png",
      "text":
          "استاد نے نرمی سے کھلونا کار کو ٹھیک کرنے میں مدد کی۔ یہ کامل نہیں تھا، لیکن اب یہ چل سکتی تھی۔"
    },
    {
      "image": "assets/images/anger_8.png",
      "text":
          "علی نے بچوں سے نرمی سے بات کی۔ “اگر ہم غصے میں چیخیں، تو دوستی بھی ٹوٹ سکتی ہے۔”"
    },
    {
      "image": "assets/images/anger_9.png",
      "text":
          "پھر علی مسکرایا اور بولا، “کھلونے ٹوٹ سکتے ہیں، لیکن دوستی زیادہ اہم ہے۔”"
    },
    {
      "image": "assets/images/anger_10.png",
      "text":
          "جلد ہی سب دوبارہ خوش ہو گئے۔ علی اپنے دوستوں کے ساتھ کھیلنے لگا اور غصے کی جگہ نرمی کو یاد رکھا۔"
    },
  ];

  @override
  void initState() {
    super.initState();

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
    await _tts.setLanguage("ur-PK");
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

          // 🔙 BACK BUTTON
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

          // 👉 NEXT BUTTON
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