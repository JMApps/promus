import 'dart:async';

import 'package:flutter/services.dart';

abstract final class QcfFontLoader {
  static final _loads = <int, Future<void>>{};

  static String family(int page) => 'QCF_P$page';

  static Future<void> load(int page) =>
      _loads[page] ??= _load(page).onError<Object>((error, stackTrace) {
        unawaited(_loads.remove(page)); // чтобы можно было повторить
        Error.throwWithStackTrace(error, stackTrace);
      });

  static Future<void> _load(int page) async {
    final data = await rootBundle.load('assets/qpc_v4/p$page.woff');
    await (FontLoader(family(page))..addFont(Future.value(data))).load();
  }
}