import 'package:material_ui/material_ui.dart';

class QuickPagePhysics extends ScrollPhysics {
  const QuickPagePhysics({super.parent});

  @override
  QuickPagePhysics applyTo(ScrollPhysics? ancestor) => QuickPagePhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 0.75,
    stiffness: 275,
    ratio: 1.05,
  );
}
