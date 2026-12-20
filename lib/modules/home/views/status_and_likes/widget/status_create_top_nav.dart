import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../../core/utils/core_utils_exporter.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../../core/widget/spacer.dart';
import '../../../data/repo/media_repository.dart';
import '../data/status_provider.dart';
import '../../../data/view_model/media_controller.dart';

class StatusCreateTopBox extends ConsumerWidget {
  const StatusCreateTopBox({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeStatus = ref.watch(activeStatusFileType);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      PopupMenuButton(
        color: Colors.black,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        position: PopupMenuPosition.under,
        splashRadius: 0,
        elevation: 0,
        itemBuilder: (context) {
          return [
            _buildStatusMenuItem(
              svgPath: AppImage.recentIcon,
              label: "Recent",
              onTapped: () {
                ref
                    .read(
                      activeStatusFileType.notifier,
                    )
                    .state = FileType.recent;
              },
            ),
            _buildStatusMenuItem(
              svgPath: AppImage.photoIcon,
              label: "Photos",
              onTapped: () {
                ref
                    .read(
                      activeStatusFileType.notifier,
                    )
                    .state = FileType.photo;
              },
            ),
            _buildStatusMenuItem(
              svgPath: AppImage.videoIcon,
              label: "Videos",
              onTapped: () {
                ref
                    .read(
                      activeStatusFileType.notifier,
                    )
                    .state = FileType.video;
              },
            ),
          ];
        },
        child: Container(
          height: 24,
          color: Colors.transparent,
          constraints: BoxConstraints(
            minWidth: 77,
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            CustomText(
              text: activeStatus.name.capitalize ?? "",
              color: Colors.white,
              fontFamily: "Lato",
              weight: FontWeight.w600,
              size: 16,
            ),
            addHorizontalSpacing(AppSpacing.small),
            Icon(
              Icons.keyboard_arrow_down_outlined,
              color: Colors.white,
            ),
          ]),
        ),
      ),
      Row(children: [
        GestureDetector(
          onTap: () {
            ref
                .read(
                  statusProvider.notifier,
                )
                .openCamera(
                  context,
                );
          },
          child: SvgPicture.asset(
            AppImage.cameraIcon,
            height: 24,
          ),
        ),
        // addHorizontalSpacing(
        //   AppSpacing.large,
        // ),

        // GestureDetector(
        //   onTap: () {
        //     Get.toNamed(
        //       Routes.createTextStatusScreen,
        //     );
        //   },
        //   child: SvgPicture.asset(
        //     AppImage.penIcon,
        //     height: 24,
        //   ),
        // ),
      ])
    ]);
  }

  PopupMenuItem<dynamic> _buildStatusMenuItem({
    required String label,
    required String svgPath,
    required Function onTapped,
  }) {
    return PopupMenuItem(
      padding: EdgeInsets.zero,
      enabled: false,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque, // Ensures full tap recognition
        onTap: () {
          Get.back();
          onTapped.call();
        },
        child: Container(
          height: 24,
          width: 138,
          color: Colors.transparent,
          child: Row(children: [
            SvgPicture.asset(
              svgPath,
            ),
            addHorizontalSpacing(
              AppSpacing.small,
            ),
            CustomText(
              text: label,
              size: 16,
              fontFamily: "Lato",
              color: Colors.white,
            )
          ]),
        ),
      ),
    );
  }
}
