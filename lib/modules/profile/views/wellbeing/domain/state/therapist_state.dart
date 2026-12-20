import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/agora_token_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/discover_therapist_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/self_help_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_booking_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_consult_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_get_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_offer_model.dart';

class TherapistsViewState {
  // Loaders
  final bool isFetchingSelfHelpLibrary;
  final bool isPostingTherapist;
  final bool isDiscovering;
  final bool isGetttingTherpistData;
  final bool isDeletingTherapist;
  final bool isGoingLive;
  final bool isUpdatingTherapist;
  final bool isGettingChatToken;
  final bool isGettingVideoToken;
  final bool isBookingTherapist;
  final bool isLoadingConsultations;
  final bool isGettingOffers;
  final bool isCreatingOffer;
  final bool isUpdatingOffer;
  final bool isDeletingOffer;

  // Data
  final TherapistBookingRes? bookingRes;
  final ResponseModel? responseModel;
  final TherapistGetRes? therapistGetRes;
  final OffersModelRes? offersModelRes;
  final TherapistConsulRes? therapistConsultation;
  final DiscoverTherapistRes? discoverTherapistRes;
  final SelfHelpRes? selfHelpRes;
  final AgoraTokenModel? chatToken;
  final AgoraTokenModel? videoToken;

  // Error
  final String? errorMessage;

  const TherapistsViewState({
    this.isFetchingSelfHelpLibrary = false,
    this.isPostingTherapist = false,
    this.isDiscovering = false,
    this.isGetttingTherpistData = false,
    this.isDeletingTherapist = false,
    this.isGoingLive = false,
    this.isUpdatingTherapist = false,
    this.isGettingChatToken = false,
    this.isGettingVideoToken = false,
    this.isBookingTherapist = false,
    this.isLoadingConsultations = false,
    this.isGettingOffers = false,
    this.isCreatingOffer = false,
    this.isUpdatingOffer = false,
    this.isDeletingOffer = false,
    this.bookingRes,
    this.responseModel,
    this.therapistGetRes,
    this.offersModelRes,
    this.therapistConsultation,
    this.discoverTherapistRes,
    this.selfHelpRes,
    this.chatToken,
    this.videoToken,
    this.errorMessage,
  });

  List<DiscoverTherapistList> get therapists =>
      discoverTherapistRes?.data?.therapists ?? const [];

  List<Consultation> get sessions =>
      therapistConsultation?.documents ?? const [];

  TherapistsViewState copyWith({
    bool? isFetchingSelfHelpLibrary,
    bool? isPostingTherapist,
    bool? isDiscovering,
    bool? isGetttingTherpistData,
    bool? isDeletingTherapist,
    bool? isGoingLive,
    bool? isUpdatingTherapist,
    bool? isGettingChatToken,
    bool? isGettingVideoToken,
    bool? isBookingTherapist,
    bool? isLoadingConsultations,
    bool? isGettingOffers,
    bool? isCreatingOffer,
    bool? isUpdatingOffer,
    bool? isDeletingOffer,
    TherapistBookingRes? bookingRes,
    ResponseModel? responseModel,
    TherapistGetRes? therapistGetRes,
    TherapistConsulRes? therapistConsultation,
    OffersModelRes? offersModelRes,
    DiscoverTherapistRes? discoverTherapistRes,
    SelfHelpRes? selfHelpRes,
    AgoraTokenModel? chatToken,
    AgoraTokenModel? videoToken,
    String? errorMessage,
  }) {
    return TherapistsViewState(
      isFetchingSelfHelpLibrary:
          isFetchingSelfHelpLibrary ?? this.isFetchingSelfHelpLibrary,
      isPostingTherapist: isPostingTherapist ?? this.isPostingTherapist,
      isDiscovering: isDiscovering ?? this.isDiscovering,
      isGetttingTherpistData:
          isGetttingTherpistData ?? this.isGetttingTherpistData,
      isDeletingTherapist: isDeletingTherapist ?? this.isDeletingTherapist,
      isGoingLive: isGoingLive ?? this.isGoingLive,
      isUpdatingTherapist: isUpdatingTherapist ?? this.isUpdatingTherapist,
      isGettingChatToken: isGettingChatToken ?? this.isGettingChatToken,
      isGettingVideoToken: isGettingVideoToken ?? this.isGettingVideoToken,
      isBookingTherapist: isBookingTherapist ?? this.isBookingTherapist,
      isLoadingConsultations:
          isLoadingConsultations ?? this.isLoadingConsultations,
      isGettingOffers: isGettingOffers ?? this.isGettingOffers,
      isCreatingOffer: isCreatingOffer ?? this.isCreatingOffer,
      isUpdatingOffer: isUpdatingOffer ?? this.isUpdatingOffer,
      isDeletingOffer: isDeletingOffer ?? this.isDeletingOffer,
      bookingRes: bookingRes ?? this.bookingRes,
      responseModel: responseModel ?? this.responseModel,
      therapistGetRes: therapistGetRes ?? this.therapistGetRes,
      offersModelRes: offersModelRes ?? this.offersModelRes,
      therapistConsultation:
          therapistConsultation ?? this.therapistConsultation,
      discoverTherapistRes: discoverTherapistRes ?? this.discoverTherapistRes,
      selfHelpRes: selfHelpRes ?? this.selfHelpRes,
      chatToken: chatToken ?? this.chatToken,
      videoToken: videoToken ?? this.videoToken,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
