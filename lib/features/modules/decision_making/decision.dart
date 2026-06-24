
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Danger%20Detection/danger.dart';
import 'Emotion%20Control/emotion.dart';
import 'Social%20Interaction/social.dart';
import 'Dailylife_Decisions/dailylife.dart';
import 'decision_urdu.dart'; // <-- add your Urdu screen file path

class DecisionMakingScreen extends StatefulWidget {
  const DecisionMakingScreen({super.key});

  @override
  State<DecisionMakingScreen> createState() => _DecisionMakingScreenState();
}

class _DecisionMakingScreenState extends State<DecisionMakingScreen> {
  bool isEnglish = true;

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
                          "Decision Making",
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      /// Language Toggle
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const DecisionMakingScreenUrdu(),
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
                                "اردو",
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
                            title: "Social Interaction",
                            imagePath: "assets/images/interaction.png",
                            color: const Color(0xFFB89EF0),
                          ),
                        ),

                        const SizedBox(width: 25),

                        SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: _buildCard(
                            context,
                            title: "Danger Detection",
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
                            title: "Emotion Control",
                            imagePath: "assets/images/emotion.png",
                            color: const Color(0xFF5DC96A),
                          ),
                        ),

                        const SizedBox(width: 25),

                        SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: _buildCard(
                            context,
                            title: "Daily Life Decisions",
                            imagePath: "assets/images/decision.png",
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
        if (title == "Daily Life Decisions") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DecisionScreen(),
            ),
          );
        }

        if (title == "Emotion Control") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const EmotionScreen(),
            ),
          );
        }

        if (title == "Danger Detection") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DangerScreen(),
            ),
          );
        }

        if (title == "Social Interaction") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const SocialScreen(),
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
            /// Image Section
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    10, 12, 10, 8),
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

            /// Text Section
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  12, 0, 12, 12),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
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