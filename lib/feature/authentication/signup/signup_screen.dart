import 'package:easy_localization/easy_localization.dart';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_max_width.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/core/widgets/p_textfield.dart';
import 'package:greener/core/widgets/toasters_util.dart';
import 'package:greener/feature/authentication/signup/cubit/signup_cubit.dart';
import 'package:greener/feature/authentication/widgets/authentication_header.dart';
import 'package:greener/feature/home/main_screen.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/widgets/profile_image.dart';
import '../login/login_screen.dart';
import '../model/user_model.dart';
import '../repository/authentication_repository.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    XFile? image;
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passController = TextEditingController();
    final TextEditingController passCheckController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final FocusNode emailFocusNode = FocusNode();
    final FocusNode passFocusNode = FocusNode();
    final FocusNode checkPassFocusNode = FocusNode();

    void submit(BuildContext context) {
      if (formKey.currentState?.validate() ?? false) {
        context.read<SignupCubit>().signupWithEmailAndPassword(
              password: passController.text,
              user: UserModel(
                name: nameController.text,
                email: emailController.text,
              ),
              image: image == null ? null : File(image!.path),
            );
      }
    }

    return BlocProvider(
      create: (context) => SignupCubit(sl<IAuthenticationRepository>()),
      // Builder: the fields' submit callbacks read the cubit provided above.
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: Constants.whiteBackground,
          body: SafeArea(
            child: PMaxWidthBox(
              maxWidth: PMaxWidth.form,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      AuthenticationHeader(
                        title: 'auth.create_account'.tr(),
                        subTitle: 'auth.signup_subtitle'.tr(),
                      ),
                      ProfileImage(onImageChanged: (data) {
                        image = data;
                      }),
                      SizedBox(height: 10.h),
                      PTextField(
                        hintText: 'auth.name'.tr(),
                        textInputType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        controller: nameController,
                        validator: (inputText) {
                          return inputText!.length < 4
                              ? 'auth.enter_valid_name'.tr()
                              : null;
                        },
                        onSubmitted: (input) {
                          FocusScope.of(context).requestFocus(emailFocusNode);
                        },
                      ),
                      SizedBox(height: 8.h),
                      PTextField(
                        focusNode: emailFocusNode,
                        hintText: 'auth.email'.tr(),
                        textInputType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        controller: emailController,
                        validator: (inputText) {
                          return inputText!.isNotEmpty
                              ? null
                              : 'auth.enter_valid_email'.tr();
                        },
                        onSubmitted: (input) {
                          FocusScope.of(context).requestFocus(passFocusNode);
                        },
                      ),
                      SizedBox(height: 8.h),
                      PTextField(
                        focusNode: passFocusNode,
                        hintText: 'auth.password'.tr(),
                        isObscured: true,
                        textInputType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.next,
                        controller: passController,
                        validator: (inputText) {
                          if (inputText!.length < 5) {
                            return 'auth.password_min'.tr();
                          }
                          return null;
                        },
                        onSubmitted: (input) {
                          FocusScope.of(context)
                              .requestFocus(checkPassFocusNode);
                        },
                      ),
                      SizedBox(height: 8.h),
                      PTextField(
                        focusNode: checkPassFocusNode,
                        hintText: 'auth.confirm_password'.tr(),
                        isObscured: true,
                        textInputType: TextInputType.visiblePassword,
                        controller: passCheckController,
                        validator: (inputText) {
                          return inputText != passController.text
                              ? 'auth.passwords_dont_match'.tr()
                              : null;
                        },
                        onSubmitted: (input) => submit(context),
                      ),
                      SizedBox(height: 20.h),
                      BlocConsumer<SignupCubit, SignupState>(
                        listener: (context, state) {
                          if (state is SignupErrorState) {
                            ToastersUtil.showFailed(msg: state.message);
                          }
                          if (state is SignupSuccessState) {
                            Navigator.pushReplacement(
                                context,
                                MaterialPageRoute<void>(
                                    settings: const RouteSettings(name: 'Main'),
                                    builder: (context) => const MainScreen()));
                            nameController.dispose();
                            emailController.dispose();
                            passController.dispose();
                            passCheckController.dispose();
                          }
                        },
                        builder: (context, state) {
                          return PButton(
                            title: 'auth.sign_up'.tr(),
                            style: PStyle.primary,
                            isFitWidth: true,
                            height: 52.h,
                            buttonSizeStyle: PButtonSizeStyle.button2XL,
                            isLoading: state is SignupLoadingState,
                            disableSingleTap: true,
                            onPressed: () => submit(context),
                          );
                        },
                      ),
                      SizedBox(height: 25.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PText(
                            title: 'auth.have_account'.tr(),
                            size: PSize.textSM,
                            fontWeight: FontWeight.w400,
                            fontColor: Constants.gray900,
                          ),
                          PButton(
                            title: 'auth.login'.tr(),
                            style: PStyle.link,
                            fontWeight: FontWeight.w500,
                            buttonSizeStyle: PButtonSizeStyle.buttonSM,
                            onPressed: () {
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute<void>(
                                      settings:
                                          const RouteSettings(name: 'Login'),
                                      builder: (context) =>
                                          const LoginScreen()));
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 35.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
