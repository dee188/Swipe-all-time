import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';

class FAQItemBox extends HookConsumerWidget {
  final String topic;
  final String description;
  const FAQItemBox({
    super.key,
    required this.topic,
    required this.description,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ValueNotifier<bool> showInfo = useState(false);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 3,
      ),
      constraints: BoxConstraints(
        minHeight: 53,
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        GestureDetector(
          onTap: () {
            showInfo.value = !showInfo.value;
          },
          child: Container(
            color: Colors.transparent,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CustomText(
                    text: topic,
                    weight: FontWeight.w500,
                    color: context.blackColor,
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_outlined,
                    color: context.textGreyColor,
                    size: 20,
                  ),
                ]),
          ),
        ),
        if (showInfo.value) ...[
          addVerticalSpacing(10),
          CustomText(
            text: description,
            color: HexColor("#70757F"),
            letterHeight: 1.3,
            letterSpacing: -.7,
          ),
        ],
      ]),
    );
  }
}
