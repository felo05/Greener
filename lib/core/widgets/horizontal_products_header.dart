import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:greener/core/constants/constants.dart';

import 'p_button.dart';
import 'p_text.dart';

class HorizontalProductsHeader extends StatelessWidget {
  final String text;
  final VoidCallback? onPressedOnSeeMore;
  final bool withSeeMore;

  const HorizontalProductsHeader(
      {super.key,
      required this.text,
      this.onPressedOnSeeMore,
      this.withSeeMore = true});

  @override
  Row build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PText(
          title: text,
          size: PSize.textXL,
          fontWeight: FontWeight.w700,
          fontColor: Constants.brand600,
        ),
        withSeeMore
            ? PButton(
                title: 'common.see_more'.tr(),
                style: PStyle.link,
                fontWeight: FontWeight.w500,
                buttonSizeStyle: PButtonSizeStyle.buttonLG,
                onPressed: onPressedOnSeeMore,
              )
            : const SizedBox.shrink()
      ],
    );
  }
}
