import 'package:flutter/widgets.dart';

class MushafPageScrollPhysics extends ScrollPhysics {
  const MushafPageScrollPhysics({super.parent});

  @override
  MushafPageScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      MushafPageScrollPhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 0.5,
    stiffness: 160,
    ratio: 1.1,
  );
}
