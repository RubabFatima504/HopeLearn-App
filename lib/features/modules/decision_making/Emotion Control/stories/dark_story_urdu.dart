
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_tts/flutter_tts.dart';

// class ImageSliderScreen extends StatefulWidget {
//   const ImageSliderScreen({super.key});

//   @override
//   State<ImageSliderScreen> createState() => _ImageSliderScreenState();
// }

// class _ImageSliderScreenState extends State<ImageSliderScreen> {
//   final PageController _pageController = PageController();
//   final FlutterTts _tts = FlutterTts();

//   int currentIndex = 0;

//   final List<Map<String, String>> slides = [
//     {
//       "image": "assets/images/dark_1.png",
//       "text":
//           "Once upon a time, there was a little boy named Ali. Ali was five years old. Ali loved his home, his toys, and his family. One evening, the sun went down, and the room became dark. Ali looked around quietly."
//     },
//     {
//       "image": "assets/images/dark_2.png",
//       "text": "The lights were off in the room. Everything looked different in the dark. Shadows moved slowly on the walls. Ali felt a little unsure. But Ali was not alone."
//     },
//     {
//       "image": "assets/images/dark_3.png",
//       "text": "Ali remembered something important. When it is dark… stay calm. Ali took a deep breath.He stood still and listened. The house was quiet and safe."
//     },  
//     {
//       "image": "assets/images/dark_4.png",
//       "text":
//           "Ali softly called, “Mama…” His voice was gentle. His mother came quickly with a small light. Ali felt better when he saw her. He was safe because he asked for help."
//     },
//     {
//       "image": "assets/images/dark_5.png",
//       "text": "His mother turned on a warm light. The room became bright again.Shadows disappeared slowly. Ali could see everything clearly. Nothing was scary at all."
//     },
//     {
//       "image": "assets/images/dark_6.png",
//       "text":
//           "His mother smiled and said gently, Ali, when it is dark, stay calm. Do not run. Do not worry.Call an adult you trust. Ali listened and nodded carefully."
//     },
//     {
//       "image": "assets/images/dark_6.png",
//       "text":
//           "Ali sat with his mother in the soft light. He felt calm, safe, and happy again. The dark was not scary anymore. Ali learned something very important today. Even in the dark… Ali is always safe."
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
//       DeviceOrientation.landscapeLeft,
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

class ImageSliderScreenUrdu extends StatefulWidget {
  const ImageSliderScreenUrdu({super.key});

  @override
  State<ImageSliderScreenUrdu> createState() => _ImageSliderScreenState();
}

class _ImageSliderScreenState extends State<ImageSliderScreenUrdu> {
  final PageController _pageController = PageController();
  final FlutterTts _tts = FlutterTts();

  int currentIndex = 0;
  bool _progressSaved = false;

  final List<Map<String, String>> slides = [
    {
      "image": "assets/images/dark_1.png",
      "text":
          "ایک زمانے میں ایک چھوٹا لڑکا تھا جس کا نام علی تھا۔ علی پانچ سال کا تھا۔ علی کو اپنا گھر، اپنے کھلونے اور اپنا خاندان بہت پسند تھا۔ ایک شام سورج غروب ہو گیا اور کمرہ اندھیرا ہو گیا۔ علی خاموشی سے چاروں طرف دیکھنے لگا۔"
    },
    {
      "image": "assets/images/dark_2.png",
      "text":
          "کمرے میں لائٹس بند تھیں۔ اندھیرے میں سب کچھ مختلف نظر آ رہا تھا۔ دیواروں پر سائے آہستہ آہستہ حرکت کر رہے تھے۔ علی تھوڑا سا گھبرا گیا۔ لیکن علی اکیلا نہیں تھا۔"
    },
    {
      "image": "assets/images/dark_3.png",
      "text":
          "علی کو ایک اہم بات یاد آئی۔ جب اندھیرا ہو… تو پرسکون رہو۔ علی نے گہری سانس لی۔ وہ خاموش کھڑا ہو گیا اور سننے لگا۔ گھر پرسکون اور محفوظ تھا۔"
    },
    {
      "image": "assets/images/dark_4.png",
      "text":
          "علی نے آہستہ سے پکارا، “امی…” اس کی آواز نرم تھی۔ اس کی ماں فوراً ایک چھوٹی سی روشنی لے کر آ گئیں۔ علی کو اپنی ماں کو دیکھ کر سکون ملا۔ اس نے مدد مانگی تو وہ محفوظ ہو گیا۔"
    },
    {
      "image": "assets/images/dark_5.png",
      "text":
          "اس کی ماں نے گرم روشنی آن کر دی۔ کمرہ دوبارہ روشن ہو گیا۔ سائے آہستہ آہستہ غائب ہو گئے۔ علی سب کچھ صاف صاف دیکھ سکتا تھا۔ اب کچھ بھی ڈراؤنا نہیں تھا۔"
    },
    {
      "image": "assets/images/dark_6.png",
      "text":
          "اس کی ماں مسکرا کر نرمی سے بولی، علی، جب اندھیرا ہو تو پرسکون رہو۔ مت بھاگو۔ مت گھبراؤ۔ کسی قابلِ اعتماد بڑے کو آواز دو۔ علی نے غور سے سنا اور سر ہلا دیا۔"
    },
    {
      "image": "assets/images/dark_6.png",
      "text":
          "علی اپنی ماں کے ساتھ نرم روشنی میں بیٹھ گیا۔ وہ دوبارہ پرسکون، محفوظ اور خوش محسوس کر رہا تھا۔ اب اندھیرا ڈراؤنا نہیں رہا تھا۔ علی نے آج ایک بہت اہم بات سیکھی۔ چاہے اندھیرا ہو… علی ہمیشہ محفوظ ہے۔"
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