import '../constants/app_constant_keys.dart';
import '../constants/app_constant_values.dart';

enum CounterMode {
  free(
    initialValue: AppConstantValues.counter0Value,
    countsDown: false,
    storageKey: AppConstantKeys.keyFreeCounterValue,
  ),
  count33(
    initialValue: AppConstantValues.counter33Value,
    countsDown: true,
    storageKey: AppConstantKeys.key33CounterValue,
  ),
  count100(
    initialValue: AppConstantValues.counter100Value,
    countsDown: true,
    storageKey: AppConstantKeys.key100CounterValue,
  ),
  count1000(
    initialValue: AppConstantValues.counter1000Value,
    countsDown: true,
    storageKey: AppConstantKeys.key1000CounterValue,
  );

  const CounterMode({
    required this.initialValue,
    required this.countsDown,
    required this.storageKey,
  });

  final int initialValue;
  final bool countsDown;
  final String storageKey;
}