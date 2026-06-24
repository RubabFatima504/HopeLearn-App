import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sharp_objects_story_urdu.dart';
import 'electric_safety_story_urdu.dart';
import 'hot_objects_story_urdu.dart';
import 'road_safety_story_urdu.dart';
import 'strangers_story_urdu.dart';

class DangerMainScreenUrdu extends StatefulWidget {
  const DangerMainScreenUrdu({super.key});

  @override
  State<DangerMainScreenUrdu> createState() => _DangerMainScreenState();
}

class _DangerMainScreenState extends State<DangerMainScreenUrdu> {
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// Background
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
                                "واپس",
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
                          "خطرے کی پہچان",
                          style: TextStyle(
                            fontSize: 22,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(width: 90),
                    ],
                  ),
                ),

                /// Cards
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _storyCard(
                          context,
                          width: cardWidth,
                          title: "بجلی کی سپلائی سے دور رہو",
                          image: "assets/images/socket_2.png",
                          color: const Color(0xFFB89EF0),
                        ),

                        const SizedBox(width: 25),

                        _storyCard(
                          context,
                          width: cardWidth,
                          title: "گرم چیزوں سے حفاظت",
                          image: "assets/images/hot_7.png",
                          color: const Color(0xFFE88A4A),
                        ),

                        const SizedBox(width: 25),

                        _storyCard(
                          context,
                          width: cardWidth,
                          title: "سڑک کی حفاظت",
                          image: "assets/images/road_2.png",
                          color: const Color(0xFF5DC96A),
                        ),

                        const SizedBox(width: 25),

                        _storyCard(
                          context,
                          width: cardWidth,
                          title: "تیز دھار چیزوں سے حفاظت",
                          image: "assets/images/sharp_2.png",
                          color: const Color(0xFFE85D8A),
                        ),

                        const SizedBox(width: 25),

                        _storyCard(
                          context,
                          width: cardWidth,
                          title: "اجنبیوں سے دور رہو",
                          image: "assets/images/stranger_5.png",
                          color: const Color(0xFF5BBCE0),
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

  Widget _storyCard(
    BuildContext context, {
    required double width,
    required String title,
    required String image,
    required Color color,
  }) {
    return SizedBox(
      width: width,
      child: _buildCard(context, title: title, imagePath: image, color: color),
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
        if (title == "بجلی کی سپلائی سے دور رہو") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ElecticitySliderScreen()),
          );
        }

        if (title == "گرم چیزوں سے حفاظت") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HotSliderScreen()),
          );
        }

        if (title == "سڑک کی حفاظت") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RoadSliderScreen()),
          );
        }

        if (title == "تیز دھار چیزوں سے حفاظت") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ImageSliderScreen()),
          );
        }

        if (title == "اجنبیوں سے دور رہو") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StrangerSliderScreen()),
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
            /// Image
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

            /// Text
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
