import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dark_story_urdu.dart';
import 'acceptingNo_story_urdu.dart';
import 'anger_story_urdu.dart';
import 'patience_story_urdu.dart';
import 'sadness_story_urdu.dart';

class EmotionStoryScreenUrdu extends StatefulWidget {
  const EmotionStoryScreenUrdu({super.key});

  @override
  State<EmotionStoryScreenUrdu> createState() =>
      _EmotionStoryScreenState();
}

class _EmotionStoryScreenState
    extends State<EmotionStoryScreenUrdu> {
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
                                "Back",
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
                          "جذبات پر قابو",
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
                              "علی غصے پر قابو پانا سیکھتا ہے",
                          image:
                              "assets/images/anger_4.png",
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
                              "علی اداسی کو نہیں کہتا ہے",
                          image:
                              "assets/images/sad_6.png",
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
                              "علی “نہیں” کو قبول کرتا ہے",
                          image:
                              "assets/images/no.png",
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
                              "علی اندھیرے میں پرسکون رہنا سیکھتا ہے",
                          image:
                              "assets/images/dark_3.png",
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
                              "علی اپنی باری کے لیے صبر سے انتظار کرتا ہے",
                          image:
                              "assets/images/patient.png",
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
            "علی غصے پر قابو پانا سیکھتا ہے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AngerSliderScreenUrdu(),
            ),
          );
        }

        if (title ==
            "علی اداسی کو نہیں کہتا ہے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const SadSliderScreenUrdu(),
            ),
          );
        }

        if (title ==
            "علی اندھیرے میں پرسکون رہنا سیکھتا ہے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const ImageSliderScreenUrdu(),
            ),
          );
        }

        if (title ==
            "علی “نہیں” کو قبول کرتا ہے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const NoSliderScreenUrdu(),
            ),
          );
        }

        if (title ==
            "علی اپنی باری کے لیے صبر سے انتظار کرتا ہے") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const PatienceSliderScreenUrdu(),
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