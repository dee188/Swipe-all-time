import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/models/social_links_model.dart';

final socialLinksProvider =
    StateNotifierProvider<SocialLinksNotifier, SocialLinkInfo>((ref) {
  return SocialLinksNotifier(ref);
});

class SocialLinksNotifier extends StateNotifier<SocialLinkInfo> {
  SocialLinksNotifier(this.ref) : super(SocialLinkInfo()) {
    // _fetchSocialLinks();
  }

  final Ref ref;

  // Future<void> _fetchSocialLinks() async {
  //   try {
  //     final userId = HiveStorage.userId.toString();

  //     state = state.copyWith(
  //       isLoading: true,
  //     );
  //     final ResponseModel<SocialLinkInfo?> response =
  //         await ref.read(socialLinksService).getSocialLinks(userId);

  //     if (response.valid) {
  //       state = response.data!;
  //     }
  //   } catch (e) {
  //     log.e("Error fetching privacy settings : ${e.toString()}");
  //   } finally {
  //     state = state.copyWith(
  //       isLoading: false,
  //     );
  //   }
  // }

  Future<void> updateSocialLinks(Map<String, dynamic> extras) async {
    try {
      final cxt = ref.read(globalBuildContextProvider);
      final userId = HiveStorage.userId.toString();

      Map<String, dynamic> payload = {"user_id": userId};
      payload.addAll(extras);

      showCustomDialog(
        cxt!,
        child: RotatingImageLoader(
          imagePath: AppImage.loader,
          size: 50,
        ),
      );
      log.d(":::The sending payload is::: $payload");
      // await ref.read(socialLinksService).updateSocialLinks(payload);
      _clearControllers();
    } catch (e) {
      log.d(":::Error from social links update :: $e ");
    } finally {
      Get.back();
    }
  }

  void updateLinkValue({required String label, String? newValue}) {
    Map<String, String> currentData = Map.from(state.updatedLinks ?? {});

    if (newValue == null || newValue.isEmpty) {
      currentData.remove(label);
    } else {
      currentData[label] = newValue;
    }

    state = state.copyWith(
      updatedLinks: currentData,
    );
  }

  void initiateUpdate() {
    Map<String, String> currentData = Map.from(state.updatedLinks ?? {});
    Map<String, dynamic> payload = {};
    for (var entry in currentData.entries) {
      log.d(":::::The entry key is ${entry.key}");
      if (entry.value.isEmpty) continue;
      switch (entry.key.toLowerCase()) {
        case 'facebook':
          payload['facebook'] = entry.value;
          break;
        case 'instagram':
          payload['instagram'] = entry.value;
          break;
        case 'x':
          payload['twitter'] = entry.value;
          break;
        case 'portfolio':
          payload['portfolio'] = entry.value;
          break;
        default:
          break;
      }
      // payload[entry.key] = entry.value;
      updateSocialLinks(payload);
    }
  }

  void _clearControllers() {
    ref.read(textControllersProvider.notifier).clearControllers([
      TextControllerStrings.facebook,
      TextControllerStrings.x,
      TextControllerStrings.instagram,
      TextControllerStrings.portfolio,
    ]);
  }
}
