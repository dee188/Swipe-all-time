import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/zodiac_match.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/views/widgets/auth_profile_widget_exporter.dart';
import 'package:swipe/modules/authentication/views/widgets/picture_tip_box.dart';

import 'date_picker.dart';

class ProfileService {
  final UIHandler uiHandler;
  ProfileService(this.uiHandler);

  void setDateOfBirth() {
    final selectedDate = Constants.genRef!.read(datePickerProvider);
    int userAge =
        DateTime.now().difference(selectedDate.selectedDate!).inDays ~/ 365;
    showSwipeBottomSheet(
      showCloseIcon: true,
      Get.context!,
      child: AgeInfoBottomSheetBox(
        userAge: userAge,
      ),
    );
  }

  void showPictureUploadTips() {
    showSwipeBottomSheet(
      Get.context!,
      height: 387.h,
      showCloseIcon: true,
      child: PictureUploadTipSheetBox(),
    );
  }

  void showZodiacBestMatch() {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: BestMatchesSheet(),
    );
  }
}
