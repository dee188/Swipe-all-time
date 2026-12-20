import 'package:file_picker/file_picker.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/add_payment_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_dash_model.dart';

/// ---------- Riverpod state ----------

final personalProfileProvider =
    StateNotifierProvider<PersonalProfileVM, PersonalProfileState>((ref) {
  return PersonalProfileVM();
});

class PersonalProfileState {
  final String? fullName; // *
  final DateTime? dob;
  final String? gender;
  final String? address; // *
  final String? country;
  final String? state;
  final bool submitting;

  const PersonalProfileState({
    this.fullName,
    this.dob,
    this.gender,
    this.address,
    this.country,
    this.state,
    this.submitting = false,
  });

  PersonalProfileState copyWith({
    String? fullName,
    DateTime? dob,
    String? gender,
    String? address,
    String? country,
    String? state,
    bool? submitting,
  }) {
    return PersonalProfileState(
      fullName: fullName ?? this.fullName,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      country: country ?? this.country,
      state: state ?? this.state,
      submitting: submitting ?? this.submitting,
    );
  }
}

class PersonalProfileVM extends StateNotifier<PersonalProfileState> {
  PersonalProfileVM() : super(const PersonalProfileState());

  void update(Map<String, dynamic> data) {
    state = state.copyWith(
      fullName: data['fullName'],
      dob: data['dob'],
      gender: data['gender'],
      address: data['address'],
      country: data['country'],
      state: data['state'],
      submitting: data['submitting'],
    );
  }
}

final professionalInfoProvider =
    StateNotifierProvider<ProfessionalInfoNotifier, ProfessionalInfoState>(
        (ref) {
  return ProfessionalInfoNotifier();
});

class ProfessionalInfoState {
  final String? title;
  final List<String> specialisations; // multi-select
  final int? years;
  final List<String> languages; // multi-select
  final List<DayAvailability> availability;
  final String? consultType; // "Paid" | "Free"
  final String? currency;
  final String? rate; // shown when Paid
  final bool submitting;

  const ProfessionalInfoState({
    this.title,
    this.specialisations = const [],
    this.years,
    this.languages = const [],
    this.availability = const [],
    this.consultType,
    this.currency,
    this.rate,
    this.submitting = false,
  });

  ProfessionalInfoState copyWith({
    String? title,
    List<String>? specialisations,
    int? years,
    List<String>? languages,
    List<DayAvailability>? availability,
    String? consultType,
    String? currency,
    String? rate,
    bool? submitting,
  }) {
    return ProfessionalInfoState(
      title: title ?? this.title,
      specialisations: specialisations ?? this.specialisations,
      years: years ?? this.years,
      languages: languages ?? this.languages,
      availability: availability ?? this.availability,
      consultType: consultType ?? this.consultType,
      currency: currency ?? this.currency,
      rate: rate ?? this.rate,
      submitting: submitting ?? this.submitting,
    );
  }
}

class ProfessionalInfoNotifier extends StateNotifier<ProfessionalInfoState> {
  ProfessionalInfoNotifier()
      : super(ProfessionalInfoState(
          availability: _defaultWeek(),
        ));

  void update(Map<String, dynamic> data) {
    state = state.copyWith(
      title: data['title'],
      specialisations: data['specialisations'],
      years: data['years'],
      languages: data['languages'],
      availability: data['availability'],
      consultType: data['consultType'],
      currency: data['currency'],
      rate: data['rate'],
      submitting: data['submitting'],
    );
  }

  static List<DayAvailability> _defaultWeek() => [
        for (final d in _weekdays) DayAvailability(day: d),
      ];
}

const _weekdays = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday'
];

class DayAvailability {
  final String day;
  final bool enabled;
  final String? from; // "09:00"
  final String? to;

  DayAvailability({
    required this.day,
    this.enabled = false,
    this.from,
    this.to,
  });

  DayAvailability copyWith({
    String? day,
    bool? enabled,
    String? from,
    String? to,
  }) =>
      DayAvailability(
        day: day ?? this.day,
        enabled: enabled ?? this.enabled,
        from: from ?? this.from,
        to: to ?? this.to,
      );
}

final therapyApproachProvider =
    StateNotifierProvider<TherapyApproachVM, TherapyApproachState>((ref) {
  return TherapyApproachVM();
});

class TherapyApproachState {
  final String? approaches; // e.g., CBT, DBT…
  final String? ageGroups; // e.g., Children, Teens…
  final List<String> sessionModes;
  final String? crisisResponse;
  final String? prompt;
  final bool submitting;
  final bool? isCreatePath;

  const TherapyApproachState({
    this.approaches,
    this.ageGroups,
    this.sessionModes = const [],
    this.crisisResponse,
    this.prompt,
    this.submitting = false,
    this.isCreatePath,
  });

  TherapyApproachState copyWith({
    String? approaches,
    String? ageGroups,
    List<String>? sessionModes,
    String? crisisResponse,
    String? prompt,
    bool? submitting,
    bool? isCreatePath,
  }) {
    return TherapyApproachState(
      approaches: approaches ?? this.approaches,
      ageGroups: ageGroups ?? this.ageGroups,
      sessionModes: sessionModes ?? this.sessionModes,
      crisisResponse: crisisResponse ?? this.crisisResponse,
      prompt: prompt ?? this.prompt,
      submitting: submitting ?? this.submitting,
      isCreatePath: isCreatePath ?? this.isCreatePath,
    );
  }
}

class TherapyApproachVM extends StateNotifier<TherapyApproachState> {
  TherapyApproachVM() : super(const TherapyApproachState());

  void update(Map<String, dynamic> data) {
    state = state.copyWith(
      approaches: data['approaches'],
      ageGroups: data['ageGroups'],
      sessionModes: data['sessionModes'],
      crisisResponse: data['crisisResponse'],
      prompt: data['prompt'],
      submitting: data['submitting'],
    );
  }
}

final credentialsProvider =
    StateNotifierProvider<CredentialsVM, CredentialsState>((ref) {
  return CredentialsVM();
});

class CredentialsState {
  final String? highestQual; // *
  final String? licenseNumber; // *
  final String? issuingBody; // *
  final PlatformFile? licenceFile; // *
  final PlatformFile? idFile; // *
  final bool submitting;

  const CredentialsState({
    this.highestQual,
    this.licenseNumber,
    this.issuingBody,
    this.licenceFile,
    this.idFile,
    this.submitting = false,
  });

  CredentialsState copyWith({
    String? highestQual,
    String? licenseNumber,
    String? issuingBody,
    PlatformFile? licenceFile,
    PlatformFile? idFile,
    bool? submitting,
  }) {
    return CredentialsState(
      highestQual: highestQual ?? this.highestQual,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      issuingBody: issuingBody ?? this.issuingBody,
      licenceFile: licenceFile ?? this.licenceFile,
      idFile: idFile ?? this.idFile,
      submitting: submitting ?? this.submitting,
    );
  }
}

class CredentialsVM extends StateNotifier<CredentialsState> {
  CredentialsVM() : super(const CredentialsState());

  void update(Map<String, dynamic> data) {
    state = state.copyWith(
      highestQual: data['highestQual'],
      licenseNumber: data['licenseNumber'],
      issuingBody: data['issuingBody'],
      licenceFile: data['licenceFile'],
      idFile: data['idFile'],
      submitting: data['submitting'],
    );
  }
}

final therapyDashboardProvider =
    StateNotifierProvider<TherapyDashboardVM, TherapyDashboardState>((ref) {
  return TherapyDashboardVM();
});

class TherapyDashboardState {
  final double walletBalance;
  final List<TherapySession> sessions;
  final List<PaymentMethod> paymentMethods;

  const TherapyDashboardState({
    this.walletBalance = 0.0,
    this.sessions = const [],
    this.paymentMethods = const [],
  });

  TherapyDashboardState copyWith({
    double? walletBalance,
    List<TherapySession>? sessions,
    List<PaymentMethod>? paymentMethods,
  }) {
    return TherapyDashboardState(
      walletBalance: walletBalance ?? this.walletBalance,
      sessions: sessions ?? this.sessions,
      paymentMethods: paymentMethods ?? this.paymentMethods,
    );
  }
}

class TherapyDashboardVM extends StateNotifier<TherapyDashboardState> {
  TherapyDashboardVM() : super(const TherapyDashboardState()) {
    loadDashboard();
  }

  void loadDashboard() {
    // Mock data — replace with API calls
    state = state.copyWith(
      walletBalance: 0.00,
      sessions: [
        TherapySession(
          therapistName: "Wade Warren",
          mode: "Chat",
          date: "MON, SEP 2025 | 5:00PM - 6:00PM",
          status: SessionStatus.pending,
        ),
        TherapySession(
          therapistName: "Wade Warren",
          mode: "Voice call",
          date: "MON, SEP 2025 | 5:00PM - 6:00PM",
          status: SessionStatus.active,
        ),
      ],
      paymentMethods: [
        PaymentMethod(
            holder: "Adekule Emeka",
            account: "1234567890",
            bank: "Access Bank"),
        PaymentMethod(
            holder: "Adekule Emeka",
            account: "9876543210",
            bank: "Access Bank"),
      ],
    );
  }
}

final offersProvider =
    StateNotifierProvider<OffersNotifier, OffersState>((ref) {
  return OffersNotifier();
});

class Offer {
  final String title;
  final String packageType;
  final String? mode;
  final double price;

  const Offer({
    required this.title,
    required this.packageType,
    this.mode,
    required this.price,
  });
}

class OffersState {
  final List<Offer> items;
  const OffersState({this.items = const []});

  OffersState copyWith({List<Offer>? items}) =>
      OffersState(items: items ?? this.items);
}

class OffersNotifier extends StateNotifier<OffersState> {
  OffersNotifier() : super(const OffersState());

  void add(Offer o) => state = state.copyWith(items: [...state.items, o]);
  void remove(Offer o) =>
      state = state.copyWith(items: state.items.where((e) => e != o).toList());
}

final addPayProvider = StateNotifierProvider<AddPayNotifier, AddPayState>(
    (ref) => AddPayNotifier());

class AddPayNotifier extends StateNotifier<AddPayState> {
  AddPayNotifier() : super(const AddPayState());

  void setBank(String? v) => state = state.copyWith(bank: v, accountName: null);
  void setAccountNumber(String v) =>
      state = state.copyWith(accountNumber: v, accountName: null);

  Future<void> verifyAccountName() async {
    if (!state.canVerify || state.verifying) return;
    state = state.copyWith(verifying: true);
    await Future.delayed(const Duration(milliseconds: 800));
    // mock response – normally returned by bank resolver
    final resolved = switch (state.accountNumber) {
      String n when n.endsWith('24') => 'Aisha Bello',
      _ => 'Tokunbo Adeyemi',
    };
    state = state.copyWith(accountName: resolved, verifying: false);
  }

  Future<bool> submit() async {
    if (!state.canSubmit) return false;
    state = state.copyWith(submitting: true);
    await Future.delayed(const Duration(milliseconds: 1200));
    state = state.copyWith(submitting: false);
    return true;
  }
}
