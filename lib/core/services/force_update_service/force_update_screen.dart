import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/core/services/force_update_service/i_force_update_service.dart';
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open the ${widget._forceUpdateService.storeName}. Please update manually.',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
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
        backgroundColor: Colors.white,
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
                        color: baseColor,
                      );
                    },
                  ),
                  SizedBox(height: 32.h),

                  // Update Required Title
                  Text(
                    'Update Required',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: baseColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),

                  // Update Message
                  Text(
                    updateMessage,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),

                  // Version Info Card
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Colors.grey[300]!, width: 1),
                    ),
                    child: Column(
                      children: [
                        _buildVersionRow(
                          'Current Version',
                          _currentVersion.isNotEmpty ? _currentVersion : '...',
                          Colors.orange[700]!,
                        ),
                        SizedBox(height: 8.h),
                        Divider(height: 1, color: Colors.grey[300]),
                        SizedBox(height: 8.h),
                        _buildVersionRow(
                          'Required Version',
                          _minimumVersion.isNotEmpty ? _minimumVersion : '...',
                          Colors.green[700]!,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32.h),

                  // Update Button
                  SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleUpdatePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: baseColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 2,
                      ),
                      child: _isLoading
                          ? SizedBox(
                              width: 24.w,
                              height: 24.w,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.system_update, size: 24.sp),
                                SizedBox(width: 8.w),
                                Text(
                                  'Update Now',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Store Info
                  Text(
                    'You will be redirected to $storeName',
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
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
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          version,
          style: TextStyle(
            fontSize: 16.sp,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
