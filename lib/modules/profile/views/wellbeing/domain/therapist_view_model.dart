import 'package:get/get.dart' as getx;
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/app_analytics.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/profile/views/wellbeing/data/impl/therapist_impl.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/state/therapist_state.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/agora_token_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/discover_therapist_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/self_help_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_booking_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_consult_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_get_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_offer_model.dart';

final therapistsViewModelProvider =
    NotifierProvider<TherapistsViewModel, TherapistsViewState>(
  TherapistsViewModel.new,
);

class TherapistsViewModel extends Notifier<TherapistsViewState> {
  late final UIHandler uiHandler;

  @override
  TherapistsViewState build() {
    uiHandler = ref.read(authenticationUIHandlerProvider);
    return const TherapistsViewState();
  }

  TherapistsRepositoryImpl get _repo => ref.read(therapistsRepoProvider);

  void _set(TherapistsViewState s) => state = s;
  void _log(String name) =>
      AppAnalytics.logEvent(name: name, parameters: {'status': 'success'});

  void _toast(String message) =>
      ToastNotification.showSimpleNotification(title: message);

  void completeProfileUpdate({
    Function()? onTapped,
    required String title,
  }) {
    HelperFunctions.openBottomSheetHandShake(
      title,
      "We have received your request. Our team would review and get back to you. ",
      buttonText: "Back to profile",
      onTapped: onTapped,
    );
  }

  void goBack() => getx.Get.back();

  Future<void> selfHelpLibrary() async {
    _set(state.copyWith(isFetchingSelfHelpLibrary: true));
    try {
      final res = await _repo.selfHelpLibrary();
      if (res.isSuccessful && res.data != null) {
        final parsed =
            SelfHelpRes.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(selfHelpRes: parsed);
        _log('selfHelpLibrary');
      } else {
        // _toast(res.message ?? 'Failed to fetch therapists');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'selfHelpLibrary',
          errorCode: 'Self Help Library Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isFetchingSelfHelpLibrary: false));
    }
  }

  // ───────────────────────── THERAPISTS ─────────────────────────
  Future<void> postTherapist({required Map<String, dynamic> body}) async {
    _set(state.copyWith(isPostingTherapist: true));
    try {
      final res = await _repo.postTherapist(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _log('therapist_post');
        _toast(res.message ?? 'Therapist posted');
        completeProfileUpdate(
          title: "Successful Request",
          onTapped: () {
            Get.offAllNamed(Routes.dashboardScreen);
          },
        );
      } else {
        _toast(res.message ?? 'Failed to post therapist');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'postTherapist',
          errorCode: 'Therapist Post Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isPostingTherapist: false));
    }
  }

  Future<void> updateTherapist({
    required String therapistId,
    required Map<String, dynamic> body,
  }) async {
    _set(state.copyWith(isUpdatingTherapist: true));
    try {
      final res = await _repo.updateTherapist(
        therapistId: therapistId,
        body: body,
      );
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _log('therapist_update');
        _toast(res.message ?? 'Therapist updated');
        completeProfileUpdate(
          title: "Successfully Updated",
          onTapped: () {
            Get.offAllNamed(Routes.dashboardScreen);
          },
        );
      } else {
        _toast(res.message ?? 'Failed to update therapist');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateTherapist',
          errorCode: 'Update Therapist Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isUpdatingTherapist: false));
    }
  }

  Future<void> discoverTherapists() async {
    _set(state.copyWith(isDiscovering: true));
    try {
      final res = await _repo.discoverTherapists();
      if (res.isSuccessful && res.data != null) {
        final parsed =
            DiscoverTherapistRes.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(discoverTherapistRes: parsed);
        _log('therapists_discover');
      } else {
        // _toast(res.message ?? 'Failed to fetch therapists');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'discoverTherapists',
          errorCode: 'Discover Therapists Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isDiscovering: false));
    }
  }

  Future<void> getTherapistsData({
    required String therapistId,
  }) async {
    _set(state.copyWith(isGetttingTherpistData: true));
    try {
      final res = await _repo.getTherapistsData(therapistId: therapistId);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            TherapistGetRes.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(therapistGetRes: parsed);
        HiveStorage.isActiveTherapist == parsed.data?.first.isPublic;
        _log('therapists_data');
      } else {
        // _toast(res.message ?? 'Failed to fetch therapists data');
        log.d('Failed to fetch therapists data ${res.message}');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'getTherapistsData',
          errorCode: 'Get Therapists Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isGetttingTherpistData: false));
    }
  }

  Future<void> getConsultation({required String therapistId}) async {
    _set(state.copyWith(isLoadingConsultations: true));
    try {
      final res = await _repo.getConsultation(therapistId: therapistId);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            TherapistConsulRes.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(therapistConsultation: parsed);
        _log('therapists_consultation');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'getConsultation',
        errorCode: 'Consultation Error',
      );
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isLoadingConsultations: false));
    }
  }

  Future<void> bookTherapist({
    required Map<String, dynamic> body,
    required String therapistId,
  }) async {
    _set(state.copyWith(isBookingTherapist: true));
    try {
      final res = await _repo.bookTherapist(
        body: body,
        therapistId: therapistId,
      );
      if (res.isSuccessful) {
        final parsed =
            TherapistBookingRes.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(bookingRes: parsed);
        _log('therapist_booking');
        // _toast(res.message ?? 'Therapist booked');
      } else {
        final errorMessage = res.message ??
            (res.data is Map<String, dynamic> && res.data['error'] is String
                ? res.data['error']
                : 'Failed to book therapist. Please try again.');
        _toast(errorMessage);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'bookTherapist',
        errorCode: 'Therapist Booking Error',
      );
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isBookingTherapist: false));
    }
  }

  Future<void> deleteTherapist({required String therapistId}) async {
    _set(state.copyWith(isDeletingTherapist: true));
    try {
      final queryParameters = {
        'therapistId': therapistId,
      };
      final res = await _repo.deleteTherapist(queryParameters: queryParameters);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _log('therapist_delete');
        _toast(res.message ?? 'Therapist deleted');
      } else {
        _toast(res.message ?? 'Failed to delete therapist');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'deleteTherapist',
          errorCode: 'Delete Therapist Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isDeletingTherapist: false));
    }
  }

  Future<void> goLive({
    required String therapistId,
  }) async {
    _set(state.copyWith(isGoingLive: true));
    try {
      final res = await _repo.goLive(therapistId: therapistId);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _log('therapist_goLive');
        HiveStorage.isActiveTherapist = true;
        _toast(res.message ?? 'Your profile has been activated successfully');
      } else {
        _toast(res.message ?? 'Failed to update live status');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'goLive',
          errorCode: 'Go Live Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isGoingLive: false));
    }
  }

  // ─────────────────────────── OFFERS ───────────────────────────
  Future<void> getOffers({
    required String therapistId,
  }) async {
    _set(state.copyWith(isGettingOffers: true));
    try {
      final res = await _repo.getOffers(therapistId: therapistId);
      if (res.isSuccessful) {
        final parsed =
            OffersModelRes.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(offersModelRes: parsed);
        _log('offers_data');
      } else {
        // _toast(res.message ?? 'Failed to fetch therapists data');
        log.d('Failed to fetch offers data ${res.message}');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'getOffersData',
          errorCode: 'Get Offers Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isGettingOffers: false));
    }
  }

  Future<void> createOffer({
    required String therapistId,
    required Map<String, dynamic> body,
  }) async {
    _set(state.copyWith(isCreatingOffer: true));
    try {
      final res = await _repo.createOffers(
        therapistId: therapistId,
        body: body,
      );
      if (res.isSuccessful) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _log('offer_create');
        _toast(res.message ?? 'Offer created');
        getOffers(therapistId: therapistId);
      } else {
        _toast(res.message ?? 'Error Creating Offer');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'createOffer',
          errorCode: 'Offer Create Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isCreatingOffer: false));
    }
  }

  Future<void> updateOffer({
    required String therapistId,
    required Map<String, dynamic> body,
  }) async {
    _set(state.copyWith(isUpdatingOffer: true));
    try {
      final res = await _repo.updateOffers(
        therapistId: therapistId,
        body: body,
      );
      if (res.isSuccessful) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _log('offer_update');
        getOffers(therapistId: therapistId);
        _toast(res.message ?? 'Offer updated');
      } else {
        _toast(res.message ?? 'Error Updating Offer');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateOffer',
          errorCode: 'Offer Update Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isUpdatingOffer: false));
    }
  }

  Future<void> deleteOffer({required String offerId}) async {
    _set(state.copyWith(isDeletingOffer: true));
    try {
      final res = await _repo.deleteOffers(offerId: offerId);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _log('offer_delete');
        _toast(res.message ?? 'Offer deleted');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'deleteOffer',
          errorCode: 'Offer Delete Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isDeletingOffer: false));
    }
  }

  // ─────────────────────────── AGORA ────────────────────────────
  Future<void> requestChatToken({
    required String type,
    required String uid,
    required int ttlSeconds,
  }) async {
    _set(state.copyWith(isGettingChatToken: true));
    try {
      final body = {
        "type": type,
        "userId": uid,
        "ttl": ttlSeconds, //e.g. 3600
      };
      final res = await _repo.getChatToken(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            AgoraTokenModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(chatToken: parsed);
        _log('agora_chat_token');
      } else {
        _toast(res.message ?? 'Failed to get chat token');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'getChatToken',
          errorCode: 'Chat Token Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isGettingChatToken: false));
    }
  }

  Future<void> requestVideoToken({
    required String type,
    required String uid,
    required String channel,
    required String publisher,
    required int ttlSeconds,
  }) async {
    _set(state.copyWith(isGettingVideoToken: true));
    try {
      final body = {
        "userId": uid,
        "type": type, //"rtc",
        "channel": channel, // "T1", //any name
        "role": publisher, //"publisher" | "subscriber"
        "ttl": ttlSeconds, //e.g. 3600
      };
      final res = await _repo.getVideoToken(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            AgoraTokenModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(videoToken: parsed);
        _log('agora_video_token');
      } else {
        _toast(res.message ?? 'Failed to get video token');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'getVideoToken',
          errorCode: 'Video Token Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isGettingVideoToken: false));
    }
  }
}
