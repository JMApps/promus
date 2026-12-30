import 'dart:io';

import 'package:flutter_html/flutter_html.dart';
import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_spacing.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../domain/entities/fortress_footnote_entity.dart';
import '../states/fortress_footnote_state.dart';

class FootnoteContainer extends StatefulWidget {
  const FootnoteContainer({
    super.key,
    required this.footnoteId,
  });

  final int footnoteId;

  @override
  State<FootnoteContainer> createState() => _FootnoteContainerState();
}

class _FootnoteContainerState extends State<FootnoteContainer> {
  @override
  void initState() {
    super.initState();
    _loadFootnote();
  }

  @override
  void didUpdateWidget(covariant FootnoteContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.footnoteId != widget.footnoteId) _loadFootnote();
  }

  void _loadFootnote() {
    final footnoteState = context.read<FortressFootnoteState>();
    final id = widget.footnoteId;

    if (footnoteState.cachedFootnoteById(id) != null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await footnoteState.loadFootnoteById(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Selector<FortressFootnoteState, (FortressFootnoteEntity?, bool, bool)>(
      selector: (_, state) => (
      state.cachedFootnoteById(widget.footnoteId),
      state.isLoading,
      state.error != null,
      ),
      builder: (context, data, _) {
        final (footnote, isLoading, hasError) = data;

        final html = switch ((footnote, isLoading, hasError)) {
          (final f?, _, _) => '${f.label} – ${f.footnote}',
          (_, true, _) => null,
          (_, _, true) => AppStrings.errorLoad,
          _ => null,
        };

        return Container(
          padding: AppPaddings.withoutTopMedium.copyWith(bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium),
          child: html == null ? (isLoading ? const Center(child: CircularProgressIndicator.adaptive()) : const SizedBox.shrink()) : Html(
            data: html,
            style: {
              '#': Style(
                padding: .zero,
                margin: .zero,
                fontSize: FontSize(16.0),
              ),
            },
          ),
        );
      },
    );
  }
}
