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
import '../../../core/utils/failure.dart';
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
                        const AuthenticationHeader(
                          title: "Welcome back",
                          subTitle: "Log in to your account",
                        ),
                        SizedBox(height: 32.h),
                        Form(
                          key: formKey,
                          child: Column(
                            children: [
                              PTextField(
                                hintText: "Email",
                                textInputType: TextInputType.emailAddress,
                                controller: emailController,
                                textInputAction: TextInputAction.next,
                                validator: (inputText) {
                                  if (inputText!.isEmpty) {
                                    return "Invalid email or phone";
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
                                hintText: "Password",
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
                                    return "Password must be at least 5 characters";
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
                                      title: "Forgot password?",
                                      style: PStyle.link,
                                      fontWeight: FontWeight.w400,
                                      buttonSizeStyle:
                                          PButtonSizeStyle.buttonSM,
                                      onPressed: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute<void>(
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
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute<void>(
                                      builder: (context) =>
                                          const MainScreen()));
                              emailController.dispose();
                              passController.dispose();
                            }
                          },
                          builder: (context, state) {
                            return PButton(
                              title: "Login",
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
                            onTap: () async {
                              final result =
                                  await sl<IAuthenticationRepository>()
                                      .authenticateWithGoogle();
                              if (!context.mounted) return;
                              result.fold((failure) {
                                if (failure is CancelledFailure) return;
                                ToastersUtil.showFailed(msg: failure.message);
                              }, (name) {
                                ToastersUtil.showSuccess(
                                    msg:
                                        "You have logged in successfully${name.isEmpty ? "" : " as $name"}");
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute<void>(
                                        builder: (context) =>
                                            const MainScreen()));
                              });
                            },
                            child: Image.asset("assets/images/google.png",
                                height: 50.h, width: 50.w),
                          ),
                        ),
                        SizedBox(height: 30.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const PText(
                              title: "Don't have an account? ",
                              size: PSize.textSM,
                              fontWeight: FontWeight.w400,
                              fontColor: Constants.gray900,
                            ),
                            PButton(
                              title: "Sign up",
                              style: PStyle.link,
                              fontWeight: FontWeight.w500,
                              buttonSizeStyle: PButtonSizeStyle.buttonSM,
                              onPressed: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute<void>(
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
