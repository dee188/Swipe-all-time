import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme/app_theme.dart';
import '../utils/app_colors.dart';
import 'core_widget_exporter.dart';
import 'spacer.dart';

class ContactUsBottomSheetBox extends StatelessWidget {
  const ContactUsBottomSheetBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildContactOptions(context),
          _buildCancelButton(context),
        ],
      ),
    );
  }

  /// Builds the contact options container
  Widget _buildContactOptions(BuildContext context) {
    return Container(
      height: 210,
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Column(
        children: [
          addVerticalSpacing(30),
          CustomText(
            text: "Contact support",
            color: context.blackColor,
            weight: FontWeight.w500,
          ),
          addVerticalSpacing(30),
          Divider(
            height: 0,
            color: context.greyColor,
          ),
          _buildContactOption(
            label: "on WhatsApp",
            onTap: () {},
            context: context,
          ),
          Divider(
            height: 0,
            color: context.greyColor,
          ),
          _buildContactOption(
            label: "via Email",
            onTap: () {},
            context: context,
          ),
        ],
      ),
    );
  }

  /// Builds a single contact option
  Widget _buildContactOption({
    required String label,
    required VoidCallback onTap,
    required BuildContext context,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.transparent,
        height: 60,
        alignment: Alignment.center,
        child: CustomText(
          text: label,
          color: ThemeColors.blueColor,
          size: 22.5,
          weight: FontWeight.w500,
        ),
      ),
    );
  }

  /// Builds the cancel button at the bottom
  Widget _buildCancelButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.back(),
      child: Container(
        height: 80,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.whiteColor,
          borderRadius: BorderRadius.circular(21),
        ),
        child: CustomText(
          text: "Cancel",
          size: 22.5,
          color: ThemeColors.blueColor,
        ),
      ),
    );
  }
}

///
///
///
// class ContactUsBottomSheetBox extends StatelessWidget {
//   const ContactUsBottomSheetBox({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//         Container(
//           height: 209.46,
//           width: double.infinity,
//           decoration: BoxDecoration(
//               color: context.whiteColor,
//               borderRadius: BorderRadius.circular(
//                 21.05,
//               )),
//           child: Column(children: [
//             addVerticalSpacing(30),
//             CustomText(
//               text: "Contact support",
//               color: context.blackColor,
//               weight: FontWeight.w500,
//             ),
//             addVerticalSpacing(30),
//             Divider(
//               height: 0,
//               color: context.greyColor,
//             ),
//             GestureDetector(
//               onTap: () {},
//               child: Container(
//                 color: Colors.transparent,
//                 height: 60,
//                 alignment: Alignment.center,
//                 child: CustomText(
//                   text: "on WhatsApp",
//                   color: ThemeColors.blueColor,
//                   size: 22.56,
//                   weight: FontWeight.w500,
//                   // fontFamily: "Poppins",
//                 ),
//               ),
//             ),
//             Divider(
//               height: 0,
//               color: context.greyColor,
//             ),
//             GestureDetector(
//               onTap: () {},
//               child: Container(
//                 color: Colors.transparent,
//                 height: 60,
//                 alignment: Alignment.center,
//                 child: CustomText(
//                   text: "via Email",
//                   color: ThemeColors.blueColor,
//                   size: 22.56,
//                   weight: FontWeight.w500,
//                   // fontFamily: "Poppins",
//                 ),
//               ),
//             ),
//           ]),
//         ),
//         GestureDetector(
//           onTap: () {
//             Get.back();
//           },
//           child: Container(
//             height: 80,
//             width: double.infinity,
//             alignment: Alignment.center,
//             decoration: BoxDecoration(
//                 color: context.whiteColor,
//                 borderRadius: BorderRadius.circular(
//                   21.05,
//                 )),
//             child: CustomText(
//               text: "Cancel",
//               size: 22.56,
//               color: ThemeColors.blueColor,
//               // fontFamily: "Poppins",
//             ),
//           ),
//         ),
//       ]),
//     );
//   }
// }
