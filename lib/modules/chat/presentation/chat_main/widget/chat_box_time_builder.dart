import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/modules/chat/data/model/chat_info.dart';

Widget buildMessageTimestamp(ChatInfo chatInfo, bool isMe) {
  return Align(
    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
    child: CustomText(
      text: DateFormat("hh:mm").format(chatInfo.createdAt).toUpperCase(),
      size: 12.sp,
      fontFamily: "Lato",
    ),
  );
}
