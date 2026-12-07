import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_text.dart';

class AuthenticationHeader extends StatelessWidget {
  const AuthenticationHeader({
    super.key,
    required this.title,
    required this.subTitle,
  });

  final String title;
  final String subTitle;

  @override
  Column build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: EdgeInsets.only(top: 64.0.h, bottom: 20.h),
        child: Center(
            child: Image.asset(
          "assets/images/Green logo.png",
          height: 75.h,
        )),
      ),
      PText(
        title: title,
        size: PSize.displayXS,
        fontWeight: FontWeight.w700,
        fontColor: Constants.gray900,
        alignText: TextAlign.center,
      ),
      const SizedBox(height: 8),
      PText(
        title: subTitle,
        size: PSize.textSM,
        fontWeight: FontWeight.w400,
        fontColor: Constants.gray500,
        alignText: TextAlign.center,
      ),
    ]);
  }
}
