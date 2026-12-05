import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:greener/feature/favorite/viewmodel/favorite_cubit.dart';
import 'package:greener/feature/my_garden/viewmodel/my_garden_cubit.dart';
import 'package:greener/feature/profile/repository/i_profile_repository.dart';

import '../../../../core/constants/kcolors.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/custom_text.dart';
import '../../../../core/widgets/custom_text_alert_dialog.dart';
import '../../../authentication/login/login_screen.dart';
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
      MaterialPageRoute(builder: (context) => EditProfileScreen(user: _user)),
    );
    if (updated != null && mounted) setState(() => _user = updated);
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: baseColor,
        centerTitle: true,
        title: const CustomText(
          text: "My Profile",
          textSize: 22,
          textColor: Colors.white,
          textWeight: FontWeight.bold,
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 120.h,
            decoration: BoxDecoration(
                color: baseColor,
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
                    backgroundColor: Colors.grey[300],
                    child: user.image == null
                        ? Icon(Icons.person,
                            size: 60.r, color: Colors.grey[600])
                        : null,
                  ),
                  SizedBox(width: 12.5.w),
                  SizedBox(
                    width: 235.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomText(
                          text: user.name ?? 'User',
                          textSize: 20,
                          overflow: TextOverflow.ellipsis,
                          textWeight: FontWeight.bold,
                          textColor: Colors.white,
                        ),
                        CustomText(
                          text: user.email ?? '',
                          overflow: TextOverflow.ellipsis,
                          textColor: Colors.white,
                          textSize: 18,
                          textWeight: FontWeight.w500,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 5.h),
          InkWell(
            onTap: _openEditProfile,
            child: Container(
              margin: EdgeInsets.all(12.0.r),
              width: double.infinity,
              height: 56.h,
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: Center(
                child: Row(
                  spacing: 30.w,
                  children: [
                    SizedBox(width: 1.w),
                    Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 32.r,
                    ),
                    const CustomText(
                      text: "Edit Profile",
                      textColor: Colors.white,
                      textWeight: FontWeight.w600,
                      textSize: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 15.h),
          const Spacer(),
          InkWell(
            child: Container(
              margin: EdgeInsets.all(12.0.r),
              width: double.infinity,
              height: 50.h,
              decoration: BoxDecoration(
                color: const Color(0xFFFD0000),
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: const Center(
                child: CustomText(
                  text: "Logout",
                  textColor: Colors.white,
                  textWeight: FontWeight.w500,
                  textSize: 20,
                ),
              ),
            ),
            onTap: () {
              CustomTextAlertDialog(context,
                  title: 'Logout',
                  content: 'Are you sure you want to logout?',
                  buttonText: 'Yes', onPressed: () async {
                // Signs out of Firebase + Google and clears local data/reminders.
                final favoriteCubit = context.read<FavoriteCubit>();
                final myGardenCubit = context.read<MyGardenCubit>();
                await sl<IAuthenticationRepository>().logout();
                // App-wide cubits outlive the session; drop the old user's data.
                favoriteCubit.reset();
                myGardenCubit.reset();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute<void>(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              });
            },
          ),
          //SizedBox(height: 12.h),
        ],
      ),
    );
  }
}
