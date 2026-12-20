import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/authentication/views/widgets/picture_tip_box.dart';

class UploadPictureView extends HookConsumerWidget {
  const UploadPictureView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // server-side images (after upload / fetched)
    final serverDocs = ref.watch(
      authViewModelProvider.select(
        (s) => s.imageModelResponse?.documents ?? <dynamic>[],
      ),
    );

    // locally picked images that may not be uploaded yet
    final localPickedMap = ref.watch(
      profileNotifierProvider.select((s) => s.images),
    );

    final isUploading = ref.watch(
      authViewModelProvider
          .select((s) => s.isFetchingImage || s.isUploadingImage),
    );

    final localHasImage =
        // ignore: unnecessary_null_comparison
        (localPickedMap?.values.any((x) => x != null)) ?? false;
    final serverHasImage = serverDocs.isNotEmpty;

    // Enable button if there's at least one image locally picked or already on server
    final canProceed = (localHasImage || serverHasImage) && !isUploading;

    useEffect(() {
      Future.microtask(() {
        ref.read(globalBuildContextProvider.notifier).state = context;
      });
      return null;
    }, []);

    ref.listen<AuthViewState>(authViewModelProvider, (prev, next) {
      // Only react when name process finishes
      if (prev?.isUploadingImage == true && next.isUploadingImage == false) {
        if (next.responseModel != null) {
          Get.toNamed(Routes.continueGetStartedScreen);
          LocalDataHandler.storeData(
            itemKey: LocalDataString.lastOnboardingPath,
            data: Routes.continueGetStartedScreen,
          );
        } else if (next.errorMessage != null) {
          ToastNotification.showCustomNotification(
            context,
            isSuccess: false,
            subTitle: next.errorMessage!,
            title: 'Error!',
          );

          // Clear the error message so it doesn’t repeat
          ref.read(authViewModelProvider.notifier).clearErrorMessage();
        }
      }
    });

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: SvgPicture.asset(
            AppImage.backIcon,
            colorFilter:
                ColorFilter.mode(context.primaryColor, BlendMode.srcIn),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(10),
              CustomText(
                text: "Add your first set of pictures",
                fontFamily: "Lato",
                letterHeight: 1.1,
                weight: FontWeight.w700,
                letterSpacing: -1,
                size: HelperFunctions.isTabletDevice(context)
                    ? 22.sp
                    : HelperFunctions.getItemSize(38, 13),
              ),
              addVerticalSpacing(10),
              SizedBox(
                width: 330.w,
                child: CustomText(
                  text:
                      "A profile of 3 or more is far more likely to get more crushes.",
                  fontFamily: "Lato",
                  letterHeight: 1.3,
                  size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                  color: context.textGreyColor,
                ),
              ),
              addVerticalSpacing(20),
              const ImageSelectionBoxBuilder(parentLabel: "profilePreview"),
              const PictureUploadTipSheetBox(),
              addVerticalSpacing(80),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SwipeBottomStackButton(
        label: "Continue",
        isClickable: canProceed,
        loading: isUploading,
        onClick: () async {
          if (!canProceed) {
            ToastNotification.showSimpleNotification(
              title: "Please upload at least one image before continuing.",
            );
            return;
          }
          LocalDataHandler.storeData(
            itemKey: LocalDataString.lastOnboardingPath,
            data: Routes.continueGetStartedScreen,
          );
          Get.toNamed(Routes.continueGetStartedScreen);
        },
      ).paddingSymmetric(horizontal: 20.w),
    );
  }
}
