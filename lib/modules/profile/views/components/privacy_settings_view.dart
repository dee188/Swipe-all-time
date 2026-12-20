// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:skeletonizer/skeletonizer.dart';
// import 'package:swipe/modules/account/presentation/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
// import '../../../../../config/theme/app_theme.dart';
// import '../../../../../core/utils/core_utils_exporter.dart';
// import '../../../../../core/widget/core_widget_exporter.dart';
// import '../../../../../core/widget/spacer.dart';
// import '../../account_main/data/get_requests/models/privacy_settings_model.dart';
// import '../../account_main/data/get_requests/providers/settings_get_privacy_provider.dart';
// import '../../account_main/widget/account_widgets_exporter.dart';
// import '../widget/notification_item_box.dart';

// class PrivacySettingsView extends HookConsumerWidget {
//   const PrivacySettingsView({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     useEffect(() {
//       return null;
//     }, []);
//     final  privacySettings = ref.watch(settingsPreferenceProvider);
//     bool isLoading = privacySettings.isLoading ?? false;
//     return Scaffold(
//       backgroundColor: context.backgroundColor,
//       appBar: AppBar(
//   leading: GestureDetector(
//     onTap = () => Get.back(),
//     child = SizedBox(
//       height: 24.h,
//       width: 24.w,
//       child: Center(
//         child: SvgPicture.asset(
//           AppImage.backIcon,
//           colorFilter: ColorFilter.mode(
//             context.primaryColor,
//             BlendMode.srcIn,
//           ),
//         ),
//       ),
//     ),
//   ),
// ),
//       body: Container(
//         height: context.deviceHeight,
//         width: context.deviceWidth,
//         padding: EdgeInsets.symmetric(
//           horizontal: Constants.pageHorizontalPadding,
//         ),
//         child: SingleChildScrollView(
//           child:
//               Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             addVerticalSpacing(10),
//             CustomText(
//               text: "Privacy settings",
//               size: 38,
//               weight: FontWeight.w600,
//               color: context.blackColor,
//             ),
//             addVerticalSpacing(30),
//             CustomText(
//               text: "Profile",
//               size: 16,
//               weight: FontWeight.w500,
//               color: context.blackColor,
//             ),
//             addVerticalSpacing(10),
//             Skeletonizer(
//               enabled: isLoading,
//               child: AccountItemSessionBox(children: [
//                 NotificationItemBox(
//                   label: "Hide profile",
//                   isLoading: isLoading,
//                   switchInitialState: privacySettings.pauseProfile,
//                   description: "Temporarily hide your profile from everyone.",
//                   onChange: (isEnable) {
//                     ref
//                         .read(
//                       settingsPrivacyProvider.notifier,
//                     )
//                         .updatePrivacy(
//                       {"hide_profile": isEnable},
//                     );
//                   },
//                 ),
//                 addVerticalSpacing(AppSpacing.medium),
//                 NotificationItemBox(
//                   isLoading: isLoading,
//                   label: "Hide age",
//                   switchInitialState: privacySettings.highAge,
//                   description: "Do not display age.",
//                   onChange: (isEnable) {
//                     ref
//                         .read(
//                       settingsPrivacyProvider.notifier,
//                     )
//                         .updatePrivacy(
//                       {"high_age": isEnable},
//                     );
//                   },
//                 ),
//                 addVerticalSpacing(AppSpacing.medium),
//                 NotificationItemBox(
//                   isLoading: isLoading,
//                   label: "Hide location",
//                   switchInitialState: privacySettings.hideLocation,
//                   description: "Do not share location.",
//                   onChange: (isEnable) {
//                     ref
//                         .read(
//                       settingsPrivacyProvider.notifier,
//                     )
//                         .updatePrivacy(
//                       {"hide_location": isEnable},
//                     );
//                   },
//                 ),
//               ]),
//             ),
//             addVerticalSpacing(AppSpacing.large),
//             CustomText(
//               text: "Other privacy",
//               size: 16,
//               weight: FontWeight.w500,
//               color: context.blackColor,
//             ),
//             addVerticalSpacing(10),
//             Skeletonizer(
//               enabled: isLoading,
//               child: AccountItemSessionBox(children: [
//                 NotificationItemBox(
//                   isLoading: isLoading,
//                   label: "Allow only verified match ",
//                   switchInitialState: prefe.onlyVerifiedMatch,
//                   description: "Only verified people can like your profile.",
//                   onChange: (isEnable) {
//                     ref
//                         .read(
//                       settingsPrivacyProvider.notifier,
//                     )
//                         .updatePrivacy(
//                       {"only_verified_match": isEnable},
//                     );
//                   },
//                 ),
//                 addVerticalSpacing(AppSpacing.medium),
//                 NotificationItemBox(
//                   isLoading: isLoading,
//                   label: "Hide goals",
//                   switchInitialState: privacySettings.hideGoals,
//                   description: "Do not display your goals.",
//                   onChange: (isEnable) {
//                     ref
//                         .read(
//                       settingsPrivacyProvider.notifier,
//                     )
//                         .updatePrivacy(
//                       {"hide_goals": isEnable},
//                     );
//                   },
//                 ),
//                 addVerticalSpacing(AppSpacing.medium),
//                 NotificationItemBox(
//                   isLoading: isLoading,
//                   label: "Hide social links",
//                   switchInitialState: privacySettings.hideSocials,
//                   description: "Do not display linked social media accounts.",
//                   onChange: (isEnable) {
//                     ref
//                         .read(
//                       settingsPrivacyProvider.notifier,
//                     )
//                         .updatePrivacy(
//                       {"hide_socials": isEnable},
//                     );
//                   },
//                 ),
//                 addVerticalSpacing(AppSpacing.medium),
//               ]),
//             ),
//           ]),
//         ),
//       ),
//     );
//   }
// }
