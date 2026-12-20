import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/model/profile/user_image_req.dart';
import 'package:swipe/modules/authentication/data/state/profile_user_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/date_picker.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_services.dart';
import 'package:swipe/modules/authentication/views/widgets/auth_profile_widget_exporter.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/models/preferences_settings_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
import 'package:swipe/modules/profile/views/components/account_main_header.dart';

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, UserProfileState>(
  (ref) {
    final authUIHandler = ref.read(authenticationUIHandlerProvider);
    final service = ProfileService(authUIHandler);
    return ProfileNotifier(ref, service, authUIHandler);
  },
);

final profileImagesProvider =
    StateProvider<List<XFile?>>((ref) => List<XFile?>.filled(6, null));

class ProfileNotifier extends StateNotifier<UserProfileState> {
  final ProfileService profileService;
  final UIHandler authUIHandler;
  final Ref ref;

  ProfileNotifier(this.ref, this.profileService, this.authUIHandler)
      : super(
          UserProfileState(activeAccountTab: AccountTab.myAccount),
        );

  void updateProfileState(Map<String, dynamic> data) {
    if (!mounted) return;
    List<String> toggle(List<String>? current, dynamic newValue) {
      final list = List<String>.from(current ?? []);
      if (newValue == null) return list;
      if (newValue is String) {
        list.contains(newValue) ? list.remove(newValue) : list.add(newValue);
      } else if (newValue is List) {
        return List<String>.from(newValue.map((e) => e.toString()));
      }
      return list;
    }

    // Read-by-alias helper: supports snake_case and camelCase inputs
    T? get<T>(String camel, String snake) {
      if (data.containsKey(camel)) return data[camel] as T?;
      if (data.containsKey(snake)) return data[snake] as T?;
      return null;
    }

    // List fields (toggling when single String arrives)
    final updatedLoveLanguages = data.containsKey('loveLanguages') ||
            data.containsKey('love_languages')
        ? toggle(state.loveLanguages, get('loveLanguages', 'love_languages'))
        : state.loveLanguages;

    final updatedCommunication = data.containsKey('communication')
        ? toggle(state.communication, data['communication'])
        : state.communication;

    final updatedCommunicationStyle = (data.containsKey('communicationStyle') ||
            data.containsKey('communication_style'))
        ? toggle(state.communicationStyle,
            get('communicationStyle', 'communication_style'))
        : state.communicationStyle;

    final updatedInterests = data.containsKey('interests')
        ? toggle(state.interests, data['interests'])
        : state.interests;

    final updatedImportantValues = (data.containsKey('importantValues') ||
            data.containsKey('important_values'))
        ? toggle(
            state.importantValues, get('importantValues', 'important_values'))
        : state.importantValues;

    final updatedDealBreakers =
        (data.containsKey('dealBreakers') || data.containsKey('deal_breakers'))
            ? toggle(state.dealBreakers, get('dealBreakers', 'deal_breakers'))
            : state.dealBreakers;

    final updatedReligionPreference = data.containsKey('religionPreference')
        ? toggle(state.religionPreference, data['religionPreference'])
        : state.religionPreference;

    final updatedGenderPreference = data.containsKey('genderPreference')
        ? toggle(state.genderPreference, data['genderPreference'])
        : state.genderPreference;

    final updatedRelationshipTypePreference =
        data.containsKey('relationshipTypePreference')
            ? toggle(state.relationshipTypePreference,
                data['relationshipTypePreference'])
            : state.relationshipTypePreference;

    // Scalar fields (handle aliases)
    final updatedPoliticalView =
        get<String>('politicalView', 'political_view') ?? state.politicalView;
    final updatedAlcohol = get<String>('alcohol', 'drinking') ??
        state.alcohol; // allow "drinking" alias
    final updatedSmoke =
        get<String>('smoke', 'smoking') ?? state.smoke; // allow "smoking" alias

    // likeMeets is a toggle: if same value arrives twice, unselect it
    final newLikeMeets = data['likeMeets'] as String?;
    final updatedLikeMeets =
        (newLikeMeets != null && newLikeMeets == state.likeMeets)
            ? null
            : newLikeMeets ?? state.likeMeets;

    final updatedEthnicity = data.containsKey('ethnicity')
        ? data['ethnicity'] as String?
        : state.ethnicity;

    state = state.copyWith(
      name: data['name'] ?? state.name,
      bio: data['bio'] ?? state.bio,
      dob: data['dob'] ?? state.dob,
      height: data['height'] ?? state.height,
      gender: data['gender'] ?? state.gender,
      showGender: data['showGender'] ?? state.showGender,
      showOnProfile: data['showOnProfile'] ?? state.showOnProfile,
      relationshipStatus:
          data['relationshipStatus'] ?? state.relationshipStatus,
      educationLevel: data['educationLevel'] ?? state.educationLevel,
      expectation: data['expectation'] ?? state.expectation,
      images: data['images'] ?? state.images,
      uploadingLabels: data['uploadingLabels'] ?? state.uploadingLabels,
      religion: data['religion'] ?? state.religion,
      alcohol: updatedAlcohol,
      smoke: updatedSmoke,
      ethnicityShort: data['ethnicityShort'] ?? state.ethnicityShort,
      relationship: data['relationship'] ?? state.relationship,
      relationshipType: data['relationshipType'] ?? state.relationshipType,
      activeAccountTab: data['activeAccountTab'] ?? state.activeAccountTab,
      likeMeets: updatedLikeMeets,
      loveLanguages: updatedLoveLanguages,
      communication: updatedCommunication,
      communicationStyle: updatedCommunicationStyle,
      interests: updatedInterests,
      ethnicity: updatedEthnicity,
      genderPreference: updatedGenderPreference,
      religionPreference: updatedReligionPreference,
      relationshipTypePreference: updatedRelationshipTypePreference,
      importantValues: updatedImportantValues,
      dealBreakers: updatedDealBreakers,
      politicalView: updatedPoliticalView,
    );
  }

  void storeDob() {
    // ➊ extract the actual DateTime? from the provider’s state
    final DateTime? dob = ref.read(datePickerProvider).selectedDate;

    if (dob == null) {
      return;
    }
    updateProfileState({"dob": dob});
    profileService.setDateOfBirth();
  }

  void showZodiacBestMatch() {
    profileService.showZodiacBestMatch();
  }

  void clearPickedImages() {
    state = state.copyWith(images: {});
  }

  Future<void> pickImage({
    required BuildContext context,
    required String label,
    String? imageUrl,
    bool isProfileImage = false,
    bool? isUpdate = false,
  }) async {
    try {
      // Step 1: Pick image
      final XFile? pickedFile = await authUIHandler.pickImage();
      if (pickedFile == null || !mounted) return;

      // Step 2: Update state to show uploading
      final updatedImages = Map<String, XFile>.from(state.images ?? {});
      final updatedUploads = Set<String>.from(state.uploadingLabels ?? {});
      updatedUploads.add(label);
      updatedImages[label] = pickedFile;

      updateProfileState({
        "images": updatedImages,
        "uploadingLabels": updatedUploads,
      });

      // Step 3: Compress directly without compute()
      final String? compressedPath =
          await authUIHandler.compressImageInIsolate(pickedFile.path);

      if (!mounted) return;

      // 🚨 Early return if compression failed
      if (compressedPath == null || compressedPath.isEmpty) {
        log.e("Image compression failed for ${pickedFile.path}");
        ToastNotification.showSimpleNotification(
          title: "Image compression failed. Please try again.",
        );
        return;
      }

      // Step 4: Update state with compressed image
      final XFile compressedXFile = XFile(compressedPath);
      updatedImages[label] = compressedXFile;
      updateProfileState({"images": updatedImages});

      // Step 5: Upload
      if (context.mounted) {
        await _uploadToServer(
          context,
          compressedPath,
          imageUrl: imageUrl,
          isUpdate: isUpdate,
          isProfileImage: isProfileImage,
        );
      }
    } catch (e, s) {
      log.e("Failed to pick or compress image: $e", stackTrace: s);
      ToastNotification.showSimpleNotification(
        title: "Image selection failed. Please try again.",
      );
    } finally {
      // Step 6: Clear uploading flag
      final updatedUploads = Set<String>.from(state.uploadingLabels ?? {});
      updatedUploads.remove(label);
      updateProfileState({"uploadingLabels": updatedUploads});
    }
  }

  Future<void> _uploadToServer(
    BuildContext widgetContext,
    String compressedImagePath, {
    String? imageUrl,
    required bool isProfileImage,
    bool? isUpdate,
  }) async {
    if (!mounted) return;
    final createImageNotifier = ref.read(authViewModelProvider.notifier);
    final globalContext = ref.read(globalBuildContextProvider)!;

    // Convert to XFile for upload
    final XFile compressedImage = XFile(compressedImagePath);

    // Step 1: Upload to Appwrite (or storage)
    final res = await AppWriteServices.appWriteUploadFile(
      filePath: compressedImage.path,
      bucketId: ApiConstants.profileBucketId,
    );

    if (res == null) return;

    final String fileId = res["\u0024id"];
    final String? userId = HiveStorage.userId;

    // Step 2: Prepare request models
    List<CreateImageRequestModel> imagesToUpload = [];

    if (isProfileImage) {
      // For profile images (brand new uploads)
      imagesToUpload.add(
        CreateImageRequestModel(
          userId: userId,
          fileId: fileId,
        ),
      );
    } else if (imageUrl != null) {
      // Updating an existing image
      final String oldFileId = HelperFunctions.extractFileId(imageUrl);
      final profileDetails = ref.read(profileViewModelProvider);
      final collections = profileDetails.profileDetails?.collections ?? [];

      final existingItem =
          collections.where((item) => item.fileId == oldFileId).firstOrNull;

      imagesToUpload.add(
        CreateImageRequestModel(
          userId: userId,
          fileId: fileId,
          docId: existingItem?.documentId,
        ),
      );
    } else {
      // Brand new image in a gallery slot
      imagesToUpload.add(
        CreateImageRequestModel(
          userId: userId,
          fileId: fileId,
        ),
      );
    }

    // Step 3: Call the correct API method
    if (imagesToUpload.isNotEmpty && globalContext.mounted) {
      if (isUpdate == true) {
        await createImageNotifier.updateImage(
          globalContext,
          images: imagesToUpload,
        );
      } else {
        await createImageNotifier.createImage(
          globalContext,
          images: imagesToUpload,
        );
      }
    }
  }

  void openAppTermsOfService({Widget? attachment}) {
    authUIHandler.openSwipeTermsOfService(
      attachment,
    );
  }

  Future<void> showBioBottomSheet() async {
    authUIHandler.openBioInputBottomSheet((val) {
      updateProfileState({"bio": val});
    });
  }

  void showOthersBottomSheet(String label) {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: PromptItemsBottomSheetBox(
        label: label,
      ),
    );
  }

  void openContactUsSheet() {
    authUIHandler.showContactUsBottomSheet();
  }

  void showAudioCentricBottomSheet() {
    authUIHandler.openAudioCentricBottomSheet();
  }

  void completeProfileUpdate() {
    final userId = HiveStorage.userId;
    final userToken = HiveStorage.accessToken;

    final isLoggedIn = userId != null && userToken.isNotEmpty == true;
    authUIHandler.showVerificationSuccess(
      "You have successfully set up your profile",
      "You can now proceed with the app",
      buttonText: isLoggedIn ? "Continue" : "Login",
      onTapped: () {
        authUIHandler.goBack();
        if (isLoggedIn) {
          Get.offAllNamed(Routes.dashboardScreen);
        } else {
          Get.offAllNamed(Routes.loginMainScreen);
        }
      },
    );
  }

  // ---------- NEW: map PreferenceSettingsInfo -> UserProfileState safely ----------
  void updatePreferencesInfo(PreferenceSettingsInfo preferenceSettingsInfo) {
    String? firstOrNull(List<String>? list) =>
        (list == null || list.isEmpty) ? null : list.first;

    state = state.copyWith(
      // Multi-selects
      loveLanguages: preferenceSettingsInfo.loveLanguages,
      religionPreference: preferenceSettingsInfo.religionPreference,
      communication: preferenceSettingsInfo.communicationStyle,
      genderPreference: preferenceSettingsInfo.genderPreference,
      relationshipTypePreference:
          preferenceSettingsInfo.relationshipTypePreference,
      interests: preferenceSettingsInfo.interests,

      // Singles mapped from preferences settings
      relationship: preferenceSettingsInfo.relationshipGoal,
      ethnicity: firstOrNull(preferenceSettingsInfo.ethnicityPreference),
      relationshipType: preferenceSettingsInfo.relationshipType,
    );
  }

  void removeImage() {
    Future.microtask(() {
      if (!mounted) return;
      updateProfileState({"images": <String, XFile>{}});
    });
  }

  void updateInterestList() {
    List<String> interests =
        ref.read(settingsPreferenceProvider).interests ?? [];
    state = state.copyWith(interests: interests);
  }
}
