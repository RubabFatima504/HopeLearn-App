import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sharing_story_urdu.dart';
import 'helping_story_urdu.dart';
import 'newfriend_story_urdu.dart';
import 'takingturns_story_urdu.dart';
import 'thankyou_story_urdu.dart';

class StoryScreenUrdu extends StatefulWidget {
  const StoryScreenUrdu({super.key});

  @override
  State<StoryScreenUrdu> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreenUrdu> {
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
                                "واپس",
                                style:
                                    TextStyle(
                                  color: Colors
                                      .white,
                                  fontWeight:
                                      FontWeight
                                          .bold,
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
                          "سماجی میل جول",
                          style:
                              TextStyle(
                            fontSize:
                                22,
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
                        _storyCard(
                          context,
                          width:
                              cardWidth,
                          title:
                              "علی ایک نیا دوست بناتا ہے",
                          image:
                              "assets/images/newfriend_9.png",
                          color:
                              const Color(
                                  0xFFB89EF0),
                        ),

                        const SizedBox(
                            width:
                                25),

                        _storyCard(
                          context,
                          width:
                              cardWidth,
                          title:
                              "علی شیئر کرنا سیکھتا ہے۔",
                          image:
                              "assets/images/share_10.png",
                          color:
                              const Color(
                                  0xFFE88A4A),
                        ),

                        const SizedBox(
                            width:
                                25),

                        _storyCard(
                          context,
                          width:
                              cardWidth,
                          title:
                              "علی شکریہ ادا کرتا ہے",
                          image:
                              "assets/images/thanks_9.png",
                          color:
                              const Color(
                                  0xFF5DC96A),
                        ),

                        const SizedBox(
                            width:
                                25),

                        _storyCard(
                          context,
                          width:
                              cardWidth,
                          title:
                              "علی اپنے دوست کو باری دیتا ہے",
                          image:
                              "assets/images/turn_8.png",
                          color:
                              const Color(
                                  0xFFE85D8A),
                        ),

                        const SizedBox(
                            width:
                                25),

                        _storyCard(
                          context,
                          width:
                              cardWidth,
                          title:
                              "علی دوسروں کی مدد کرنا سیکھتا ہے",
                          image:
                              "assets/images/help_7.png",
                          color:
                              const Color(
                                  0xFF5BBCE0),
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
      child: _buildCard(
        context,
        title: title,
        imagePath: image,
        color: color,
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
        if (title ==
            "علی ایک نیا دوست بناتا ہے"
) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const FriendSliderScreenUrdu(),
            ),
          );
        }

        if (title ==
            "علی شیئر کرنا سیکھتا ہے۔") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const ShareSliderScreenUrdu(),
            ),
          );
        }

        if (title ==
            "علی شکریہ ادا کرتا ہے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const ThanksSliderScreenUrdu(),
            ),
          );
        }

        if (title ==
            "علی اپنے دوست کو باری دیتا ہے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const TurnsSliderScreenUrdu(),
            ),
          );
        }

        if (title ==
            "علی دوسروں کی مدد کرنا سیکھتا ہے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const HelpSliderScreenUrdu(),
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
              child: Text(
                title,
                maxLines: 2,
                overflow:
                    TextOverflow
                        .ellipsis,
                style:
                    const TextStyle(
                  fontSize: 18,
                  color:
                      Colors.white,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}