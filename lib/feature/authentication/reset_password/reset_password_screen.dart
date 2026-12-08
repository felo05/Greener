import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_max_width.dart';
import 'package:greener/core/widgets/custom_app_bar.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_textfield.dart';
import 'package:greener/core/widgets/toasters_util.dart';
import 'package:greener/feature/authentication/reset_password/cubit/reset_password_cubit.dart';

import '../../../core/di/service_locator.dart';
import '../repository/authentication_repository.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    void submit(BuildContext context) {
      if (formKey.currentState?.validate() ?? false) {
        context.read<ResetPasswordCubit>().resetPassword(emailController.text);
      }
    }

    return Scaffold(
      backgroundColor: Constants.whiteBackground,
      appBar: CustomAppBar(
        isBackButton: true,
        title: 'auth.reset_password'.tr(),
      ),
      body: BlocProvider(
        create: (context) =>
            ResetPasswordCubit(sl<IAuthenticationRepository>()),
        // Builder: submit reads the cubit provided above.
        child: Builder(
          builder: (context) => PMaxWidthBox(
            maxWidth: PMaxWidth.form,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(12.r),
              child: Column(
                children: [
                  Form(
                    key: formKey,
                    child: PTextField(
                      hintText: 'auth.email'.tr(),
                      textInputType: TextInputType.emailAddress,
                      controller: emailController,
                      validator: (inputText) {
                        return inputText!.isNotEmpty
                            ? null
                            : 'auth.enter_valid_email'.tr();
                      },
                      onSubmitted: (input) => submit(context),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
                    listener: (context, state) {
                      if (state is ResetPasswordSuccessState) {
                        Navigator.pop(context);
                        emailController.dispose();
                        ToastersUtil.showSuccess(
                            msg: 'auth.reset_email_sent'.tr());
                      } else if (state is ResetPasswordErrorState) {
                        ToastersUtil.showFailed(msg: state.message);
                      }
                    },
                    builder: (context, state) {
                      return PButton(
                        title: 'auth.send_reset_link'.tr(),
                        style: PStyle.primary,
                        isFitWidth: true,
                        height: 52.h,
                        buttonSizeStyle: PButtonSizeStyle.button2XL,
                        isLoading: state is ResetPasswordLoadingState,
                        disableSingleTap: true,
                        onPressed: () => submit(context),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
