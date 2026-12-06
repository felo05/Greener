import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/core/widgets/custom_text.dart';
import 'package:greener/feature/authentication/login/login_screen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/services/storage_service/i_storage_service.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            "assets/images/Background.png",
            height: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            top: 20,
            left: 5,
            child: Image.asset(
              "assets/images/White logo.png",
              height: 40.h,
            ),
          ),
          const OnboardingBody(),
        ],
      ),
    );
  }
}

class OnboardingBody extends StatefulWidget {
  const OnboardingBody({super.key});

  @override
  State<OnboardingBody> createState() => _OnboardingBodyState();
}

class _OnboardingBodyState extends State<OnboardingBody> {
  final PageController _pageController = PageController();
  int counter = 0;
  final List<Color> dotsColor = [
    const Color(0xff1BBC65),
    const Color(0xff28332D).withValues(alpha: .6),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const List<String> title = ["Welcome to Greener", "Grow Together"];
    const List<String> body = [
      "Discover a world of sustainable living. Greener helps you make eco-friendly choices every day, for a better tomorrow.",
      "Join our community and grow together. Track your progress, share your journey, and inspire others to live greener."
    ];
    const List<String> nextButton = ["Next", "Get Started"];
    const List<String> previousButton = ["Skip Intro", "Go Back"];
    final IStorageService storageService = sl<IStorageService>();

    return Center(
      child: Container(
        margin: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 50.h, top: 60.h),
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 25.h),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          color: whitenColor.withValues(alpha: 0.97),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: title.length,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    counter = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      SizedBox(
                        height: 150.h,
                        width: 212.w,
                        child: SvgPicture.asset("assets/images/onboarding${index + 1}.svg"),
                      ),
                      SizedBox(height: 18.h),
                      CustomText(
                        text: title[index],
                        textSize: 26,
                        textWeight: FontWeight.bold,
                        textColor: const Color(0xff28332D),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      SizedBox(
                        width: 253.w,
                        child: CustomText(
                          text: body[index],
                          textSize: 16,
                          textColor: const Color(0xff28332D).withValues(alpha: .7),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: 24.h),
            SmoothPageIndicator(
              controller: _pageController,
              count: title.length,
              effect: ExpandingDotsEffect(
                dotHeight: 10.r,
                dotWidth: 10.r,
                activeDotColor: dotsColor[0],
                dotColor: dotsColor[1],
                expansionFactor: 3,
              ),
            ),
            SizedBox(height: 32.h),
            Row(
              children: [
                TextButton(
                  onPressed: () async {
                    if (counter == 0) {
                      await storageService.inFirstTime();
                      if (!context.mounted) return;
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(builder: (context) => const LoginScreen()),
                      );
                    } else {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: CustomText(
                    text: previousButton[counter],
                    textSize: 16,
                    textColor: const Color(0xff28332D),
                    textWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () async {
                    if (counter == 0) {
                      await _pageController.nextPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      await storageService.inFirstTime();
                      if (!context.mounted) return;
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(builder: (context) => const LoginScreen()),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(8.r),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff1BBC65), Color(0xff17994C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xff1BBC65).withValues(alpha: 0.18),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    width: 140.w,
                    height: 44.h,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomText(
                            text: nextButton[counter],
                            textSize: 17,
                            textColor: whitenColor,
                            textWeight: FontWeight.w600,
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            counter == 0 ? Icons.arrow_forward_rounded : Icons.check_rounded,
                            color: whitenColor,
                            size: 22.r,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
