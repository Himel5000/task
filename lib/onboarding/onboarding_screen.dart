import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../location/location_screen.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final List<Map<String, String>> onboardData = [
    {
      "image": "assets/onboarding1.png",
      "title": "Sync with Nature’s Rhythm",
      "desc":
      "Experience a peaceful transition into the evening with alarms that always sync with sunset. Your perfect, efficient, dreamy 5 minutes before sundown."
    },
    {
      "image": "assets/onboarding2.png",
      "title": "Effortless & Automatic",
      "desc":
      "No need to set alarms manually. Wisely calculates the sunset time for your location and alerts you on time."
    },
    {
      "image": "assets/onboarding3.png",
      "title": "Relax & Unwind",
      "desc":
      "Hope to take the courage to pursue your dreams."
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (index) => setState(() => _page = index),
            itemCount: onboardData.length,
            itemBuilder: (context, index) {
              final data = onboardData[index];
              return Column(
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          data["image"]!,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.2),
                                Colors.black.withOpacity(0.9),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 50,
                          right: 20,
                          child: (_page != onboardData.length - 1)
                              ? TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => LocationScreen()),
                              );
                            },
                            child: const Text("Skip",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16)),
                          )
                              : SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data["title"]!,
                          style: const TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data["desc"]!,
                          style: const TextStyle(
                              fontSize: 15, color: Colors.white70, height: 1.4),
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: SmoothPageIndicator(
                            controller: _controller,
                            count: onboardData.length,
                            effect: const WormEffect(
                                dotColor: Colors.white30,
                                activeDotColor: Color(0xff7B4CDF),
                                spacing: 10),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xff7B4CDF),
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            if (_page < onboardData.length - 1) {
                              _controller.nextPage(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.ease);
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => LocationScreen()),
                              );
                            }
                          },
                          child: Text(
                              _page == onboardData.length - 1
                                  ? "Finish"
                                  : "Next",
                              style: const TextStyle(fontSize: 16, color: Colors.white)),
                        )
                      ],
                    ),
                  )
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}


