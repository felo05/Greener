import 'package:easy_localization/easy_localization.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/services/force_update_service/i_force_update_service.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/core/widgets/toasters_util.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shown instead of the app when this version is below the minimum set in
/// Remote Config. It can't be dismissed: the only way out is updating.
class ForceUpdateScreen extends StatefulWidget {
  const ForceUpdateScreen(this._forceUpdateService, {super.key});
  final IForceUpdateService _forceUpdateService;
  @override
  State<ForceUpdateScreen> createState() => _ForceUpdateScreenState();
}

class _ForceUpdateScreenState extends State<ForceUpdateScreen> {
  String _currentVersion = '';
  String _minimumVersion = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadVersionInfo();
  }

  Future<void> _loadVersionInfo() async {
    final versionInfo = await widget._forceUpdateService.getVersionInfo();
    if (!mounted) return;
    setState(() {
      _currentVersion = versionInfo.current;
      _minimumVersion = versionInfo.minimum;
    });
  }

  Future<void> _handleUpdatePressed() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final opened = await widget._forceUpdateService.openStore();

      if (!opened && mounted) {
        // Show error if store couldn't be opened
        await ToastersUtil.showFailed(
          msg: 'force_update.open_failed'
              .tr(args: [widget._forceUpdateService.storeName]),
          dismissDuration: 4,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final updateMessage = widget._forceUpdateService.updateMessage;
    final storeName = widget._forceUpdateService.storeName;

    return PopScope(
      canPop: false, // Prevent back button
      child: Scaffold(
        backgroundColor: Constants.white,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo
                  Image.asset(
                    'assets/images/Green logo.png',
                    width: 120.w,
                    height: 120.w,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.update,
                        size: 120.sp,
                        color: Constants.brand600,
                      );
                    },
                  ),
                  SizedBox(height: 32.h),

                  // Update Required Title
                  PText(
                    title: 'force_update.title'.tr(),
                    size: PSize.displayXS,
                    fontWeight: FontWeight.w700,
                    fontColor: Constants.brand600,
                    alignText: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),

                  // Update Message
                  PText(
                    title: updateMessage.tr(),
                    size: PSize.textMD,
                    fontWeight: FontWeight.w400,
                    fontColor: Constants.gray700,
                    alignText: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),

                  // Version Info Card
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Constants.gray100,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Constants.gray300, width: 1),
                    ),
                    child: Column(
                      children: [
                        _buildVersionRow(
                          'force_update.current_version'.tr(),
                          _currentVersion.isNotEmpty ? _currentVersion : '...',
                          Constants.warning600,
                        ),
                        SizedBox(height: 8.h),
                        const Divider(height: 1, color: Constants.gray300),
                        SizedBox(height: 8.h),
                        _buildVersionRow(
                          'force_update.required_version'.tr(),
                          _minimumVersion.isNotEmpty ? _minimumVersion : '...',
                          Constants.brand700,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32.h),

                  // Update Button
                  PButton(
                    title: 'force_update.update_now'.tr(),
                    leftIcon: Icons.system_update,
                    style: PStyle.primary,
                    isFitWidth: true,
                    height: 52.h,
                    buttonSizeStyle: PButtonSizeStyle.button2XL,
                    isLoading: _isLoading,
                    disableSingleTap: true,
                    onPressed: _handleUpdatePressed,
                  ),
                  SizedBox(height: 16.h),

                  // Store Info
                  PText(
                    title: 'force_update.redirected'.tr(args: [storeName]),
                    size: PSize.textXS,
                    fontWeight: FontWeight.w400,
                    fontColor: Constants.gray600,
                    alignText: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVersionRow(String label, String version, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PText(
          title: label,
          size: PSize.textSM,
          fontWeight: FontWeight.w500,
          fontColor: Constants.gray700,
        ),
        PText(
          title: version,
          size: PSize.textMD,
          fontWeight: FontWeight.w700,
          fontColor: color,
        ),
      ],
    );
  }
}
