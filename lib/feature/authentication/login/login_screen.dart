import 'package:easy_localization/easy_localization.dart';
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
import 'package:greener/feature/authentication/signup/signup_screen.dart';
import 'package:greener/feature/home/main_screen.dart';

import '../../../core/di/service_locator.dart';
import '../repository/authentication_repository.dart';
import '../reset_password/reset_password_screen.dart';
import '../widgets/authentication_header.dart';
import 'cubit/login_cubit.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final FocusNode passFocusNode = FocusNode();
    // One cubit for the screen: the password field's keyboard submit and the
    // Login button must drive the same state the listener below reacts to.
    return BlocProvider(
      create: (context) => LoginCubit(sl<IAuthenticationRepository>()),
      child: Builder(
          builder: (context) => Scaffold(
              backgroundColor: Constants.whiteBackground,
              // Scrolls when it doesn't fit (landscape, keyboard open) and is
              // capped to a form width on tablets.
              body: SafeArea(
                child: PMaxWidthBox(
                  maxWidth: PMaxWidth.form,
                  child: PFillScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: Column(
                      children: [
                        AuthenticationHeader(
                          title: 'auth.welcome_back'.tr(),
                          subTitle: 'auth.login_subtitle'.tr(),
                        ),
                        SizedBox(height: 32.h),
                        Form(
                          key: formKey,
                          child: Column(
                            children: [
                              PTextField(
                                hintText: 'auth.email'.tr(),
                                textInputType: TextInputType.emailAddress,
                                controller: emailController,
                                textInputAction: TextInputAction.next,
                                validator: (inputText) {
                                  if (inputText!.isEmpty) {
                                    return 'auth.invalid_email_or_phone'.tr();
                                  }
                                  return null;
                                },
                                onSubmitted: (input) {
                                  FocusScope.of(context)
                                      .requestFocus(passFocusNode);
                                },
                              ),
                              const SizedBox(height: 12),
                              PTextField(
                                focusNode: passFocusNode,
                                hintText: 'auth.password'.tr(),
                                controller: passController,
                                isObscured: true,
                                onSubmitted: (input) {
                                  if (formKey.currentState?.validate() ??
                                      false) {
                                    context
                                        .read<LoginCubit>()
                                        .loginWithEmailAndPassword(
                                            email: emailController.text,
                                            password: input);
                                  }
                                },
                                textInputType: TextInputType.visiblePassword,
                                validator: (inputText) {
                                  if (inputText!.length < 5) {
                                    return 'auth.password_min'.tr();
                                  }
                                  return null;
                                },
                              ),
                              Row(
                                children: [
                                  const Spacer(),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: PButton(
                                      title: 'auth.forgot_password'.tr(),
                                      style: PStyle.link,
                                      fontWeight: FontWeight.w400,
                                      buttonSizeStyle:
                                          PButtonSizeStyle.buttonSM,
                                      onPressed: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute<void>(
                                                settings: const RouteSettings(
                                                    name: 'ResetPassword'),
                                                builder: (context) =>
                                                    const ResetPasswordScreen()));
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        SizedBox(height: 24.h),
                        BlocConsumer<LoginCubit, LoginState>(
                          listener: (context, state) {
                            if (state is LoginErrorState) {
                              ToastersUtil.showFailed(msg: state.message);
                            }
                            if (state is LoginSuccessState) {
                              final name = state.displayName;
                              if (name != null) {
                                ToastersUtil.showSuccess(
                                    msg: name.isEmpty
                                        ? 'auth.logged_in'.tr()
                                        : 'auth.logged_in_as'.tr(args: [name]));
                              }
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute<void>(
                                      settings:
                                          const RouteSettings(name: 'Main'),
                                      builder: (context) =>
                                          const MainScreen()));
                              emailController.dispose();
                              passController.dispose();
                            }
                          },
                          builder: (context, state) {
                            return PButton(
                              title: 'auth.login'.tr(),
                              style: PStyle.primary,
                              isFitWidth: true,
                              height: 52.h,
                              buttonSizeStyle: PButtonSizeStyle.button2XL,
                              isLoading: state is LoginLoadingState,
                              disableSingleTap: true,
                              onPressed: () {
                                if (formKey.currentState?.validate() ?? false) {
                                  context
                                      .read<LoginCubit>()
                                      .loginWithEmailAndPassword(
                                          email: emailController.text,
                                          password: passController.text);
                                }
                              },
                            );
                          },
                        ),
                        SizedBox(height: 40.h),
                        Center(
                          child: InkWell(
                            onTap: () =>
                                context.read<LoginCubit>().signInWithGoogle(),
                            child: Image.asset("assets/images/google.png",
                                height: 50.h, width: 50.w),
                          ),
                        ),
                        SizedBox(height: 30.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PText(
                              title: 'auth.no_account'.tr(),
                              size: PSize.textSM,
                              fontWeight: FontWeight.w400,
                              fontColor: Constants.gray900,
                            ),
                            PButton(
                              title: 'auth.sign_up'.tr(),
                              style: PStyle.link,
                              fontWeight: FontWeight.w500,
                              buttonSizeStyle: PButtonSizeStyle.buttonSM,
                              onPressed: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute<void>(
                                        settings:
                                            const RouteSettings(name: 'Signup'),
                                        builder: (context) =>
                                            const SignupScreen()));
                              },
                            ),
                          ],
                        ),
                        SizedBox(height: 35.h),
                      ],
                    ),
                  ),
                ),
              ))),
    );
  }
}
