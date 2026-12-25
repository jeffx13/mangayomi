import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// By the shortest side: a phone on its side is over 600 wide.
bool sizeWantsNavRail(Size size) => size.shortestSide >= 600;

/// A phone on its side: too low for a bar along the foot.
bool isSideways(Size size) =>
    !isTv && size.width > size.height && size.height < 500;

/// On a phone on its side, and on a tablet or computer unless Glass was picked.
bool wantsNavRail(Size size, {bool glassPicked = false}) =>
    isSideways(size) || sizeWantsNavRail(size) && !glassPicked;

extension BuildContextExtensions on BuildContext {
  Color get primaryColor {
    return Theme.of(this).primaryColor;
  }

  Color get textColor {
    return themeData.textTheme.bodyLarge!.color!;
  }

  ThemeData get themeData {
    return Theme.of(this);
  }

  double height(double data) {
    return MediaQuery.of(this).size.height * data;
  }

  double width(double data) {
    return MediaQuery.of(this).size.width * data;
  }

  bool get isTablet {
    return MediaQuery.of(this).size.width >= 600;
  }
}
