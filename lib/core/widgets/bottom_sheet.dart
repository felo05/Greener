import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:material_ui/material_ui.dart';
import 'p_text.dart';

import 'p_image.dart';

class ModalBottomSheet {
  void modalBottomSheetMenu({
    required BuildContext context,
    required Map<String, String> menuItems,
    Color? iconColor,
    PSize fontSize = PSize.large,
    required void Function(String type) getType,
    double? height = 350,
    double? widthIcon = 30,
    double? heightIcon = 30,
    double? isMinLeadingWidth = 40,
  }) {
    final isTablet = PDeviceType.isTablet(context);
    showModalBottomSheet<void>(
        context: context,
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width / (isTablet ? 1.5 : 1)),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(40),
            topLeft: Radius.circular(40),
          ),
        ),
        builder: (builder) {
          return Container(
            padding: const EdgeInsets.only(top: 20, bottom: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 100,
                    padding: const EdgeInsets.only(bottom: 20),
                    child: const Divider(
                      color: Constants.gray200,
                      height: 4,
                      thickness: 7,
                    )),
                ListView(
                  padding: EdgeInsets.zero,
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  children: menuItems.keys
                      .map((e) => Material(
                            type: MaterialType.transparency,
                            child: ListTile(
                                visualDensity: VisualDensity.compact,
                                onTap: () {
                                  getType(e);
                                },
                                minLeadingWidth: isMinLeadingWidth,
                                minVerticalPadding: 0,
                                title: PText(
                                  title: e,
                                  fontColor: e.toLowerCase().contains('delete')
                                      ? Constants.red1
                                      : Constants.gray800,
                                  size: fontSize,
                                  fontWeight: FontWeight.w500,
                                ),
                                leading: menuItems[e] != null &&
                                        menuItems[e]!.isNotEmpty
                                    ? iconColor == null
                                        ? PImage(
                                            menuItems[e]!,
                                            width: widthIcon,
                                            height: heightIcon,
                                            color: e
                                                    .toLowerCase()
                                                    .contains('delete')
                                                ? Constants.red1
                                                : Constants.gray800,
                                          )
                                        : PImage(
                                            menuItems[e]!,
                                            width: 30,
                                            height: 30,
                                            fit: BoxFit.cover,
                                          )
                                    : null),
                          ))
                      .toList(),
                ),
              ],
            ),
          );
        });
  }
}
