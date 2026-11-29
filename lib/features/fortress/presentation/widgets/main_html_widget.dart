import 'package:material_ui/material_ui.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../../../core/constants/font_families.dart';
import 'footnote_container.dart';

class MainHtmlWidget extends StatelessWidget {
  const MainHtmlWidget({
    super.key,
    required this.htmlContent,
    required this.fontSize,
    required this.textAlign,
  });

  final String htmlContent;
  final double fontSize;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return Html(
      data: htmlContent,
      style: {
        '#': Style(
          fontSize: FontSize(fontSize),
          padding: .zero,
          margin: .zero,
          textAlign: textAlign,
        ),
        'a': Style(
          padding: HtmlPaddings.all(4),
          margin: .zero,
          color: appColors.primary,
          fontFamily: FontFamilies.notoNaskh,
          fontSize: FontSize(14.0),
        ),
        'small': Style(
          fontSize: FontSize(10.0),
          color: appColors.secondary,
        ),
      },
      onLinkTap: (String? footnoteId, _, _) async {
        await showModalBottomSheet(
          context: (context),
          useSafeArea: true,
          isScrollControlled: true,
          builder: (_) => FootnoteContainer(
            footnoteId: int.parse(footnoteId!),
          ),
        );
      },
    );
  }
}
