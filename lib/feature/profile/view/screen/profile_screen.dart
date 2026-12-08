import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_max_width.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/authentication/session/session_cubit.dart';
import 'package:greener/feature/profile/repository/i_profile_repository.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/p_alert_dialog.dart';
import '../../../../core/widgets/p_button.dart';
import '../../../../core/widgets/p_text.dart';
import '../../../settings/view/settings_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  /// Read per screen instance (not `static`), so a new login shows the new
  /// user, and refreshed after editing.
  late UserModel _user = sl<IProfileRepository>().currentUser() ?? UserModel();

  Future<void> _openEditProfile() async {
    final updated = await Navigator.push<UserModel>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: 'EditProfile'),
        builder: (context) => EditProfileScreen(user: _user),
      ),
    );
    if (updated != null && mounted) setState(() => _user = updated);
  }

  Future<void> _confirmLogout() async {
    final session = context.read<SessionCubit>();
    await PAlertDialog.showConfirmation(
      context: context,
      title: 'common.logout'.tr(),
      body: 'profile.logout_confirm'.tr(),
      confirmText: 'common.yes'.tr(),
      onConfirm: () async {
        Navigator.of(context).pop();
        // MyApp clears the user's data and opens the login screen.
        await session.logout();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      appBar: CustomAppBar(title: 'profile.title'.tr()),
      body: PFillScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 120.h,
              decoration: BoxDecoration(
                  color: Constants.brand600,
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50.r),
                      bottomRight: Radius.circular(50.r))),
              child: Padding(
                padding: EdgeInsets.all(16.0.r),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 40.r,
                      backgroundImage: user.image != null
                          ? CachedNetworkImageProvider(user.image!)
                          : null,
                      backgroundColor: Constants.gray300,
                      child: user.image == null
                          ? Icon(Icons.person,
                              size: 60.r, color: Constants.gray600)
                          : null,
                    ),
                    SizedBox(width: 12.5.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PText(
                            title: user.name ?? 'common.user'.tr(),
                            size: PSize.textXL,
                            fontWeight: FontWeight.w700,
                            fontColor: Constants.white,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          PText(
                            title: user.email ?? '',
                            size: PSize.textMD,
                            fontWeight: FontWeight.w500,
                            fontColor: Constants.white,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 5.h),
            _formWidth(Padding(
              padding: EdgeInsets.all(12.0.r),
              child: PButton(
                title: 'profile.edit'.tr(),
                leftIcon: Icons.edit,
                style: PStyle.primary,
                isFitWidth: true,
                height: 52.h,
                buttonSizeStyle: PButtonSizeStyle.button2XL,
                disableSingleTap: true,
                onPressed: _openEditProfile,
              ),
            )),
            _formWidth(Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0.r),
              child: PButton(
                title: 'profile.settings'.tr(),
                leftIcon: Icons.settings_outlined,
                style: PStyle.tertiary,
                isFitWidth: true,
                height: 52.h,
                buttonSizeStyle: PButtonSizeStyle.button2XL,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    settings: const RouteSettings(name: 'Settings'),
                    builder: (_) => const SettingsScreen(),
                  ),
                ),
              ),
            )),
            const Spacer(),
            _formWidth(Padding(
              padding: EdgeInsets.all(12.0.r),
              child: PButton(
                title: 'common.logout'.tr(),
                style: PStyle.secondaryError,
                isFitWidth: true,
                height: 52.h,
                buttonSizeStyle: PButtonSizeStyle.button2XL,
                disableSingleTap: true,
                onPressed: _confirmLogout,
              ),
            )),
          ],
        ),
      ),
    );
  }

  /// Keeps the buttons form-width on tablets while the banner spans the
  /// screen. (Not [PMaxWidthBox]: this sits under an IntrinsicHeight.)
  static Widget _formWidth(Widget child) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PMaxWidth.form),
          child: child,
        ),
      );
}
