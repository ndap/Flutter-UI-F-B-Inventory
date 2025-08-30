import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'platform_detector.dart';
import 'mobile_restriction_handler.dart';

class MobileRestrictionWrapper extends StatefulWidget {
  final Widget child;
  final bool showDialogOnMobile;
  final bool showScreenOnMobile;

  const MobileRestrictionWrapper({
    Key? key,
    required this.child,
    this.showDialogOnMobile = true,
    this.showScreenOnMobile = false,
  }) : super(key: key);

  @override
  State<MobileRestrictionWrapper> createState() =>
      _MobileRestrictionWrapperState();
}

class _MobileRestrictionWrapperState extends State<MobileRestrictionWrapper> {
  bool _isMobile = false;
  bool _isMobileLayout = false;

  @override
  void initState() {
    super.initState();
    _checkPlatform();
  }

  void _checkPlatform() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isMobile = PlatformDetector.isMobilePlatform();
      final isMobileLayout = kIsWeb
          ? PlatformDetector.isMobileLayout(context)
          : false;

      if (isMobile != _isMobile || isMobileLayout != _isMobileLayout) {
        setState(() {
          _isMobile = isMobile;
          _isMobileLayout = isMobileLayout;
        });

        if ((isMobile || isMobileLayout) && widget.showDialogOnMobile) {
          MobileRestrictionHandler.checkAndHandleMobileRestriction(context);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if ((_isMobile || _isMobileLayout) && widget.showScreenOnMobile) {
      return PlatformDetector.buildMobileRestrictionScreen();
    }

    // Jika menggunakan layout mobile, tampilkan screen pembatasan
    if (_isMobileLayout && !widget.showScreenOnMobile) {
      return Scaffold(
        backgroundColor: Colors.grey.shade100,
        body: Center(child: PlatformDetector.buildExpandScreenWidget(context)),
        );
    }

    return widget.child;
  }
}

// Widget helper untuk mengecek platform di widget tree
class PlatformCheckWidget extends StatelessWidget {
  final Widget Function(bool isMobile, bool isMobileLayout) builder;
  final bool Function(BuildContext)? customCheck;

  const PlatformCheckWidget({
    super.key,
    required this.builder,
    this.customCheck,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile =
        customCheck?.call(context) ?? PlatformDetector.isMobilePlatform();
    final isMobileLayout = PlatformDetector.isMobileLayout(context);
    return builder(isMobile, isMobileLayout);
  }
}

// Mixin untuk menambahkan fungsi pengecekan platform ke StatefulWidget
mixin PlatformCheckMixin<T extends StatefulWidget> on State<T> {
  bool get isMobilePlatform => PlatformDetector.isMobilePlatform();

  bool get isMobileLayout => PlatformDetector.isMobileLayout(context);

  bool get isWebsiteWithMobileLayout =>
      PlatformDetector.isWebsiteWithMobileLayout(context);

  void showMobileRestriction() {
    MobileRestrictionHandler.checkAndHandleMobileRestriction(context);
  }

  Widget buildMobileRestrictionScreen() {
    return PlatformDetector.buildMobileRestrictionScreen();
  }

  Widget buildExpandScreenWidget() {
    return PlatformDetector.buildExpandScreenWidget(context);
  }

  bool canAccessApp() {
    return MobileRestrictionHandler.canAccessApp(context);
  }
}
