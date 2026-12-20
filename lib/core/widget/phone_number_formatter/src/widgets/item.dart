import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../config/theme/app_theme.dart';
import '../../../../utils/core_utils_exporter.dart';
import '../../../spacer.dart';
import '../models/country_model.dart';
import '../utils/util.dart';

/// [Item]
class Item extends StatelessWidget {
  final Country? country;
  final bool? showFlag;
  final bool? useEmoji;
  final TextStyle? textStyle;
  final bool withCountryNames;
  final double? leadingPadding;
  final bool trailingSpace;

  const Item({
    super.key,
    this.country,
    this.showFlag,
    this.useEmoji,
    this.textStyle,
    this.withCountryNames = false,
    this.leadingPadding = 12,
    this.trailingSpace = true,
  });

  @override
  Widget build(BuildContext context) {
    String dialCode = (country?.dialCode ?? '');
    if (trailingSpace) {
      dialCode = dialCode.padRight(5, "   ");
    }
    return Container(
      height: context.isSmallDevice ? 50 : 50.h,
      padding: EdgeInsets.symmetric(
        horizontal: 12,
      ),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: context.fieldColor.withValues(
            alpha: 0.6,
          ),
          border: Border.all(
            color: context.borderColor,
            width: 1,
          )),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Flag(
              country: country,
              showFlag: showFlag,
              useEmoji: useEmoji,
            ),
            SizedBox(width: 8.w),
            Text(
              "${country?.dialCode?.toUpperCase()}",
              textDirection: TextDirection.ltr,
              style: textStyle?.copyWith(
                fontWeight: FontWeight.w400,
                fontSize:
                    HelperFunctions.isTabletDevice(context) ? 10.sp : 15.sp,
              ),
            ),
            addHorizontalSpacing(4),
            Icon(
              Icons.arrow_drop_down_outlined,
              color: context.textGreyColor,
            ),
          ]),
    );
  }
}

class _Flag extends StatelessWidget {
  final Country? country;
  final bool? showFlag;
  final bool? useEmoji;

  const _Flag({this.country, this.showFlag, this.useEmoji});

  @override
  Widget build(BuildContext context) {
    return country != null && showFlag!
        ? Container(
            child: useEmoji!
                ? Text(
                    Utils.generateFlagEmojiUnicode(country?.alpha2Code ?? ''),
                    style: Theme.of(context).textTheme.headlineSmall,
                  )
                : Image.asset(
                    country!.flagUri,
                    width: context.isSmallDevice ? 21 : 25,
                    height: context.isSmallDevice ? 18 : 20,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
          )
        : const SizedBox.shrink();
  }
}
