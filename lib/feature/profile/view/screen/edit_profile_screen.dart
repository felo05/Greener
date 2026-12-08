import 'package:easy_localization/easy_localization.dart';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_max_width.dart';
import 'package:greener/core/widgets/profile_image.dart';
import 'package:greener/core/widgets/toasters_util.dart';
import 'package:greener/feature/profile/viewmodel/edit_profile_cubit.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/p_alert_dialog.dart';
import '../../../../core/widgets/p_button.dart';
import '../../../../core/widgets/p_textfield.dart';
import '../../../authentication/model/user_model.dart';
import '../../repository/i_profile_repository.dart';

class EditProfileScreen extends StatelessWidget {
  EditProfileScreen({super.key, required this.user});

  final UserModel user;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    _nameController.text = user.name ?? '';
    XFile? image;
    return Scaffold(
      backgroundColor: Constants.whiteBackground,
      appBar: CustomAppBar(
        isBackButton: true,
        title: 'profile.edit'.tr(),
        onBackPressed: () {
          if (user.name != _nameController.text) {
            PAlertDialog.showConfirmation(
              context: context,
              title: 'profile.discard_title'.tr(),
              body: 'profile.discard_body'.tr(),
              cancelText: 'common.close'.tr(),
              confirmText: 'common.discard'.tr(),
              onConfirm: () {
                _nameController.dispose();
                Navigator.pop(context);
                Navigator.pop(context);
              },
            );
          } else {
            _nameController.dispose();
            Navigator.pop(context);
          }
        },
      ),
      // Fills the screen with the button at the bottom, scrolling when the
      // keyboard or landscape leaves too little height.
      body: PMaxWidthBox(
        maxWidth: PMaxWidth.form,
        child: PFillScrollView(
          child: Form(
              key: _formKey,
              child: Column(
                children: [
                  ProfileImage(
                      initialImageUrl: user.image,
                      onImageChanged: (data) {
                        image = data;
                      }),
                  SizedBox(height: 10.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: PTextField(
                      controller: _nameController,
                      hintText: 'auth.name'.tr(),
                      textInputType: TextInputType.text,
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            value.length < 3) {
                          return 'profile.enter_valid_name'.tr();
                        } else if (value == user.name && image == null) {
                          return 'profile.enter_new_name'.tr();
                        }
                        return null;
                      },
                    ),
                  ),
                  const Spacer(),
                  BlocProvider(
                    create: (context) =>
                        EditProfileCubit(sl<IProfileRepository>()),
                    child: BlocConsumer<EditProfileCubit, EditProfileState>(
                      listener: (context, state) {
                        if (state is EditProfileSuccess) {
                          // Hand the updated user back to ProfileScreen.
                          Navigator.pop(context, state.user);
                        }
                        if (state is EditProfileError) {
                          ToastersUtil.showFailed(msg: state.errorMessage);
                        }
                      },
                      builder: (context, state) {
                        return Padding(
                          padding: EdgeInsets.all(12.0.r),
                          child: PButton(
                            title: 'profile.save_changes'.tr(),
                            style: PStyle.primary,
                            isFitWidth: true,
                            height: 52.h,
                            buttonSizeStyle: PButtonSizeStyle.button2XL,
                            isLoading: state is EditProfileLoading,
                            disableSingleTap: true,
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                final name = _nameController.text.trim();
                                context.read<EditProfileCubit>().editProfile(
                                      // Only send fields that actually changed.
                                      newName: name == user.name ? null : name,
                                      image: image == null
                                          ? null
                                          : File(image!.path),
                                    );
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              )),
        ),
      ),
    );
  }
}
