import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_text.dart';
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

    final isShort = MediaQuery.sizeOf(context).height < 500;
    return Center(
      // Phone-sized card on tablets rather than one stretched to the edges.
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: PMaxWidth.form, maxHeight: 720),
        child: Container(
          margin: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            bottom: isShort ? 16 : 50.h,
            top: isShort ? 56 : 60.h,
          ),
          padding: EdgeInsets.symmetric(
              horizontal: 32.w, vertical: isShort ? 12 : 25.h),
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            color: Constants.whiteBackground.withValues(alpha: 0.97),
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
                    final illustration = SvgPicture.asset(
                        "assets/images/onboarding${index + 1}.svg");
                    final text = Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PText(
                          title: title[index],
                          size: PSize.displayXS,
                          fontWeight: FontWeight.w700,
                          fontColor: const Color(0xff28332D),
                          alignText: TextAlign.center,
                        ),
                        SizedBox(height: 16.h),
                        SizedBox(
                          width: 253.w,
                          child: PText(
                            title: body[index],
                            size: PSize.textMD,
                            fontWeight: FontWeight.w400,
                            fontColor:
                                const Color(0xff28332D).withValues(alpha: .7),
                            alignText: TextAlign.center,
                          ),
                        ),
                      ],
                    );
                    return LayoutBuilder(builder: (context, constraints) {
                      // Short and wide (phone landscape): illustration beside
                      // the text, so neither has to shrink to nothing.
                      if (constraints.maxWidth > constraints.maxHeight * 1.5) {
                        return Row(
                          children: [
                            Expanded(child: illustration),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Center(
                                  child: SingleChildScrollView(child: text)),
                            ),
                          ],
                        );
                      }
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(
                                height: 150.h,
                                width: 212.w,
                                child: illustration),
                            SizedBox(height: 18.h),
                            text,
                          ],
                        ),
                      );
                    });
                  },
                ),
              ),
              SizedBox(height: isShort ? 8 : 24.h),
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
              SizedBox(height: isShort ? 8 : 32.h),
              Row(
                children: [
                  PButton(
                    title: previousButton[counter],
                    style: PStyle.link,
                    textColor: const Color(0xff28332D),
                    fontWeight: FontWeight.w500,
                    disableSingleTap: true,
                    onPressed: () async {
                      if (counter == 0) {
                        await storageService.inFirstTime();
                        if (!context.mounted) return;
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute<void>(
                              settings: const RouteSettings(name: 'Login'),
                              builder: (context) => const LoginScreen()),
                        );
                      } else {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                  ),
                  const Spacer(),
                  PButton(
                    title: nextButton[counter],
                    style: PStyle.primary,
                    icon: counter == 0
                        ? Icons.arrow_forward_rounded
                        : Icons.check_rounded,
                    iconAlignment: ImageAlignment.right,
                    width: 140.w,
                    height: 44.h,
                    borderRadius: 8.r,
                    titleMaxLines: 1,
                    disableSingleTap: true,
                    gradient: const LinearGradient(
                      colors: [Color(0xff1BBC65), Color(0xff17994C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xff1BBC65).withValues(alpha: 0.18),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    onPressed: () async {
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
                          MaterialPageRoute<void>(
                              settings: const RouteSettings(name: 'Login'),
                              builder: (context) => const LoginScreen()),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
