import 'package:flutter/widgets.dart';

class MushafPageScrollPhysics extends ScrollPhysics {
  const MushafPageScrollPhysics({super.parent});

  @override
  MushafPageScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      MushafPageScrollPhysics(parent: buildParent(ancestor));

  /// Скорость доводки страницы.
  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 0.4,
    stiffness: 400, // больше — резче
    ratio: 1.0, // без отскока
  );

  /// Насколько короткий взмах уже считается перелистыванием.
  @override
  double get minFlingDistance => 8;

  @override
  double get minFlingVelocity => 30;
}