import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../states/fortress_count_state.dart';

class FortressCounterButton extends StatelessWidget {
  final int count;

  const FortressCounterButton({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FortressCountState(count),
      child: Consumer<FortressCountState>(
        builder: (context, state, _) => RawGestureDetector(
          gestures: {
            LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(() => LongPressGestureRecognizer(duration: const Duration(seconds: 2)), (r) => r.onLongPress = state.resetCount,
            ),
          },
          child: SizedBox(
            height: 115,
            width: 115,
            child: IconButton.filledTonal(
              onPressed: state.decrement,
              icon: Padding(
                padding: AppPaddings.large,
                child: state.isFinished ? const Icon(Icons.replay, size: 35) : Text('${state.countValue}',
                  style: AppTextStyles.medium.copyWith(
                    fontSize: 35.0,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
