import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/html/controllers/html_controller.dart';
import 'package:sixam_mart_delivery/features/html/helper/legal_text_formatter.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

class HtmlViewerScreen extends StatefulWidget {
  final bool isPrivacyPolicy;
  const HtmlViewerScreen({super.key, required this.isPrivacyPolicy});

  @override
  State<HtmlViewerScreen> createState() => _HtmlViewerScreenState();
}

class _HtmlViewerScreenState extends State<HtmlViewerScreen> {

  @override
  void initState() {
    super.initState();

    Get.find<HtmlController>().getHtmlText(widget.isPrivacyPolicy);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileTokens.of(context).page,

      appBar: CustomAppBarWidget(title: widget.isPrivacyPolicy ? 'privacy_policy'.tr : 'terms_condition'.tr),

      body: GetBuilder<HtmlController>(builder: (htmlController) {
        final ProfileTokens t = ProfileTokens.of(context);

        /// the text sits in one white card on the soft page; headings are bold, section headings are green
        return htmlController.htmlText != null ? SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 28 + MediaQuery.of(context).padding.bottom),
          physics: const BouncingScrollPhysics(),
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: FlowCard(
              radius: 20,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: HtmlWidget(
                LegalTextFormatter.format(htmlController.htmlText ?? ''),
                key: Key(widget.isPrivacyPolicy ? 'privacy_policy' : 'terms_condition'),
                textStyle: TextStyle(
                  fontSize: Dimensions.fontSizeDefault,
                  height: 1.6,
                  color: t.textSecondary,
                ),
                customStylesBuilder: (element) {
                  final String heading = _hex(t.text);
                  switch (element.localName) {
                    case 'h1':
                      return {'font-size': '22px', 'font-weight': 'bold', 'color': heading, 'margin': '0 0 14px 0'};
                    case 'h2':
                      return {'font-size': '17px', 'font-weight': 'bold', 'color': _hex(t.brand), 'margin': '26px 0 8px 0'};
                    case 'p':
                      if (element.classes.contains('lead')) {
                        return {'margin': '0 0 8px 0', 'font-weight': 'bold', 'color': heading};
                      }
                      return {'margin': '0 0 12px 0'};
                    case 'ul':
                    case 'ol':
                      return {'margin': '0 0 12px 0'};
                    case 'li':
                      return {'margin': '0 0 6px 0'};
                    case 'strong':
                      return {'font-weight': 'bold', 'color': heading};
                  }
                  return null;
                },
                onTapUrl: (String url) {
                  return launchUrlString(url, mode: LaunchMode.externalApplication);
                },
              ),
            ),
          )),
        ) : Center(child: CircularProgressIndicator(color: t.brand));
      }),
    );
  }

  /// A colour as the "#rrggbb" text the HTML styles need.
  String _hex(Color c) {
    final int rgb = c.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }
}
