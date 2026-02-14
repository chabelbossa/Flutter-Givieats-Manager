import 'package:flutter/material.dart';

enum DeviceType { phone, tablet }

class Responsive {
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.shortestSide;
    if (width >= 600) return DeviceType.tablet;
    return DeviceType.phone;
  }

  static bool isTablet(BuildContext context) {
    return getDeviceType(context) == DeviceType.tablet;
  }

  static bool isPhone(BuildContext context) {
    return getDeviceType(context) == DeviceType.phone;
  }

  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  static double screenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double screenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static double contentWidth(BuildContext context) {
    if (isTablet(context)) {
      return screenWidth(context) - 260;
    }
    return screenWidth(context);
  }

  static EdgeInsets screenPadding(BuildContext context) {
    if (isTablet(context)) {
      return const EdgeInsets.all(24);
    }
    return const EdgeInsets.all(16);
  }
}

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context) phone;
  final Widget Function(BuildContext context)? tablet;

  const ResponsiveBuilder({
    super.key,
    required this.phone,
    this.tablet,
  });

  @override
  Widget build(BuildContext context) {
    if (Responsive.isTablet(context) && tablet != null) {
      return tablet!(context);
    }
    return phone(context);
  }
}
