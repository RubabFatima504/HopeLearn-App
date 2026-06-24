import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Danger%20Detection/danger_urdu.dart';
import 'Emotion%20Control/emotion_urdu.dart';
import 'Social%20Interaction/social_urdu.dart';
import 'Dailylife_Decisions/dailylife_urdu.dart';

import 'decision.dart'; // ✅ English screen import

class DecisionMakingScreenUrdu extends StatefulWidget {
  const DecisionMakingScreenUrdu({super.key});

  @override
  State<DecisionMakingScreenUrdu> createState() => _DecisionMakingScreenState();
}

class _DecisionMakingScreenState extends State<DecisionMakingScreenUrdu> {
  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // ✅ SAME AS ENGLISH SCREEN
    final cardWidth = screenWidth * 0.38;
    final cardHeight = screenWidth * 0.75;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// Background Image
          Image.asset(
            "assets/images/child_dashboard_bg.png",
            fit: BoxFit.cover,
          ),

          SafeArea(
            child: Column(
              children: [
                /// Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      /// Back Button
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4DBBCE),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.arrow_back_ios_new,
                                color: Colors.white,
                                size: 16,
                              ),
                              SizedBox(width: 5),
                              Text(
                                "Back",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      /// Title
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4DBBCE),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          "فیصلہ سازی",
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      /// 🔁 LANGUAGE TOGGLE (URDU → ENGLISH)
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const DecisionMakingScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4DBBCE),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.language,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                "ENG",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// Cards Section
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: _buildCard(
                            context,
                            title: " سماجی رابطه",
                            imagePath:
                                "assets/images/interaction.png",
                            color: const Color(0xFFB89EF0),
                          ),
                        ),

                        const SizedBox(width: 25),

                        SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: _buildCard(
                            context,
                            title: "خطرے کا پتہ لگانا",
                            imagePath:
                                "assets/images/danger_detection.png",
                            color: const Color(0xFFE88A4A),
                          ),
                        ),

                        const SizedBox(width: 25),

                        SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: _buildCard(
                            context,
                            title: "جذبات پر قابو",
                            imagePath:
                                "assets/images/emotion.png",
                            color: const Color(0xFF5DC96A),
                          ),
                        ),

                        const SizedBox(width: 25),

                        SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: _buildCard(
                            context,
                            title: "روزمرہ زندگی کے فیصلے",
                            imagePath:
                                "assets/images/decision.png",
                            color: const Color(0xFFE85D8A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required String imagePath,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () {
        if (title == "روزمرہ زندگی کے فیصلے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DecisionScreenUrdu(),
            ),
          );
        }

        if (title == "جذبات پر قابو") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const EmotionScreenUrdu(),
            ),
          );
        }

        if (title == "خطرے کا پتہ لگانا") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DangerScreenUrdu(),
            ),
          );
        }

        if (title == " سماجی رابطه") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const SocialScreenUrdu(),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "4 Games",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}