import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'stories/emotion_main.dart';
import 'games/emotion_game.dart';

class EmotionScreen extends StatefulWidget {
  const EmotionScreen({super.key});

  @override
  State<EmotionScreen> createState() =>
      _EmotionScreenState();
}

class _EmotionScreenState
    extends State<EmotionScreen> {
  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth =
        MediaQuery.of(context).size.width;

    final cardWidth = screenWidth * 0.42;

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
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                    children: [
                      /// Back Button
                      GestureDetector(
                        onTap: () =>
                            Navigator.pop(
                                context),
                        child: Container(
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration:
                              BoxDecoration(
                            color:
                                const Color(
                                    0xFF4DBBCE),
                            borderRadius:
                                BorderRadius
                                    .circular(
                                        30),
                          ),
                          child:
                              const Row(
                            children: [
                              Icon(
                                Icons
                                    .arrow_back_ios_new,
                                color: Colors
                                    .white,
                                size: 16,
                              ),
                              SizedBox(
                                  width:
                                      5),
                              Text(
                                "Back",
                                style:
                                    TextStyle(
                                  color: Colors
                                      .white,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      /// Title
                      Container(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal:
                              20,
                          vertical:
                              8,
                        ),
                        decoration:
                            BoxDecoration(
                          color:
                              const Color(
                                  0xFF4DBBCE),
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      30),
                        ),
                        child:
                            const Text(
                          "Emotion Control",
                          style:
                              TextStyle(
                            fontSize:
                                24,
                            color: Colors
                                .white,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ),

                      const SizedBox(
                          width: 90),
                    ],
                  ),
                ),

                /// Cards
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets
                            .all(16),
                    child: ListView(
                      scrollDirection:
                          Axis.horizontal,
                      children: [
                        SizedBox(
                          width:
                              cardWidth,
                          child:
                              _buildCard(
                            context,
                            title:
                                "Learn",
                            imagePath:
                                "assets/images/learn.png",
                            color:
                                const Color(
                                    0xFFB89EF0),
                          ),
                        ),

                        const SizedBox(
                            width:
                                25),

                        SizedBox(
                          width:
                              cardWidth,
                          child:
                              _buildCard(
                            context,
                            title:
                                "Play",
                            imagePath:
                                "assets/images/play.png",
                            color:
                                const Color(
                                    0xFFE88A4A),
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
        if (title == "Learn") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const EmotionStoryScreen(),
            ),
          );
        }

        if (title == "Play") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const EmotionGame(),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius:
              BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            /// Image
            Expanded(
              flex: 7,
              child: Padding(
                padding:
                    const EdgeInsets
                        .fromLTRB(
                  10,
                  12,
                  10,
                  8,
                ),
                child: ClipRRect(
                  borderRadius:
                      BorderRadius
                          .circular(
                              16),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    width: double
                        .infinity,
                  ),
                ),
              ),
            ),

            /// Text
            Padding(
              padding:
                  const EdgeInsets
                      .fromLTRB(
                12,
                0,
                12,
                12,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Text(
                    title,
                    style:
                        const TextStyle(
                      fontSize:
                          20,
                      color: Colors
                          .white,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),
                  const SizedBox(
                      height: 4),
                  const Text(
                    "2 Activities",
                    style:
                        TextStyle(
                      color: Colors
                          .white70,
                      fontSize:
                          13,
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