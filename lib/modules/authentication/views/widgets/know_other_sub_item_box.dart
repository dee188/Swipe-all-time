import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/helper_functions.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/app_colors.dart' show ThemeColors;
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../domain/view_model/notifier/idea_match_provider.dart';

class KnowOthersSubItemBox extends StatefulHookConsumerWidget {
  final String label, description;
  final double? height;
  final int? maxLines;
  final bool toPreFill;
  final TextEditingController? textController;
  final Function(String?)? onChange;

  const KnowOthersSubItemBox({
    super.key,
    required this.label,
    required this.description,
    this.height,
    this.toPreFill = false,
    this.onChange,
    this.textController,
    this.maxLines,
  });

  @override
  ConsumerState<KnowOthersSubItemBox> createState() =>
      _KnowOthersSubItemBoxState();
}

class _KnowOthersSubItemBoxState extends ConsumerState<KnowOthersSubItemBox> {
  late TextEditingController textCtrl;

  @override
  void initState() {
    super.initState();
    textCtrl = widget.textController ?? TextEditingController();
    if (widget.toPreFill) {
      textCtrl.text = widget.description;
    }
  }

  @override
  void dispose() {
    if (widget.textController == null) {
      textCtrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<int> remainingChars = useState(200);
    final idealState = ref.watch(idealMatchProvider);
    bool isActive = idealState == widget.label;

    return GestureDetector(
      onTap: () {
        if (isActive) {
          ref.read(idealMatchProvider.notifier).state = "";
        } else {
          ref.read(idealMatchProvider.notifier).state = widget.label;
        }
      },
      child: Container(
        color: Colors.transparent,
        constraints: BoxConstraints(
          minHeight: widget.height ?? 66,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        fontFamily: "Lato",
                        text: widget.label,
                        size: HelperFunctions.isTabletDevice(context) ? 12 : 16,
                        letterSpacing: -0.2,
                        overflow: TextOverflow.ellipsis,
                        color: context.textBlackColor,
                      ),
                      if (!isActive) ...[
                        addVerticalSpacing(5),
                        CustomText(
                          fontFamily: "Lato",
                          text: widget.description,
                          size: 14,
                          letterSpacing: -0.2,
                          overflow: TextOverflow.ellipsis,
                          color: context.ashColor,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  isActive
                      ? Icons.keyboard_arrow_down_outlined
                      : Icons.arrow_forward_ios_rounded,
                  color: context.textGreyColor,
                  size: 20.sp,
                ),
              ],
            ),
            if (isActive) ...[
              addVerticalSpacing(10),
              CustomLabelTextField(
                hintText: "",
                radius: 7,
                minLines: 2,
                noMaxLine: true,
                textCtrl: textCtrl,
                textInputForm: [LengthLimitingTextInputFormatter(200)],
                onChange: (value) {
                  if (widget.onChange != null) {
                    widget.onChange!(value);
                  }
                  remainingChars.value = 200 - (value?.length ?? 0);
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: CustomText(
                  text: "${remainingChars.value}",
                  color: remainingChars.value < 10
                      ? ThemeColors.redColor
                      : context.ashColor,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
