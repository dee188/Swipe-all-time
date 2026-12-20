import 'package:collection/collection.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/cores/others/local_storage.dart'; // for HiveStorage.userId (or pass in)
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';

TherapistApplicationRequest buildTherapistApplicationRequest(WidgetRef ref) {
  final p = ref.read(personalProfileProvider);
  final prof = ref.read(professionalInfoProvider);
  final cred = ref.read(credentialsProvider);
  final appr = ref.read(therapyApproachProvider);

  final timeFormatter = DateFormat.Hm(); // formats as "HH:mm"

  String normalizeTo24Hour(String raw) {
    try {
      final parsed12h = DateFormat("hh:mma").parse(raw.toUpperCase());
      return timeFormatter.format(parsed12h); // => "00:00" or "12:00"
    } catch (_) {
      try {
        final parsed24h = DateFormat.Hm().parse(raw);
        return timeFormatter.format(parsed24h);
      } catch (_) {
        return raw;
      }
    }
  }

  final slots = prof.availability
      .where((d) =>
          d.enabled &&
          (d.from?.isNotEmpty ?? false) &&
          (d.to?.isNotEmpty ?? false))
      .map((d) => AvailabilitySlot(
            day: WeekdayX.fromLabel(d.day.toLowerCase()),
            fromTime: normalizeTo24Hour(d.from!),
            toTime: normalizeTo24Hour(d.to!),
          ))
      .toList();

  // groups served: parse comma/pipe separated free text into enums if user typed it here
  final groups = (appr.ageGroups ?? '')
      .split(RegExp(r'[,\|]'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .map(GroupServedX.fromLabel)
      .toList();

  // session modes
  final modes = appr.sessionModes.map(SessionModeX.fromLabel).toList();

  // gender
  final gender =
      p.gender == null ? Gender.preferNotToSay : GenderX.fromLabel(p.gender!);

  // consultation type & rate
  final consultationType = (prof.consultType ?? 'Free') == 'Paid'
      ? ConsultationType.paid
      : ConsultationType.free;

  final int rateCents = (() {
    if (consultationType == ConsultationType.free) return 0;
    final raw = prof.rate?.trim();
    if (raw == null || raw.isEmpty) return 0;
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    final dollars = double.tryParse(cleaned) ?? 0.0;
    return (dollars * 100).round();
  })();

  return TherapistApplicationRequest(
    userId: HiveStorage.userId ?? '', // or pass in explicitly
    fullName: p.fullName ?? '',
    dateOfBirth: p.dob == null
        ? ''
        : "${p.dob!.year.toString().padLeft(4, '0')}-"
            "${p.dob!.month.toString().padLeft(2, '0')}-"
            "${p.dob!.day.toString().padLeft(2, '0')}",
    gender: gender,

    residentialAddress: p.address ?? '',
    countryOfPractice: p.country ?? '',
    stateOfPractice: p.state ?? '',
    cityOfPractice: '', // not captured in your UI (leave blank or add a field)

    professionalTitle: prof.title ?? '',
    yearsOfExperience: prof.years ?? 0,

    specializations: prof.specialisations,
    languagesSpoken: prof.languages,
    availability: slots,

    consultationType: consultationType,
    highestQualification: cred.highestQual ?? '',
    licenseCertNumber: cred.licenseNumber ?? '',
    issuingBody: cred.issuingBody ?? '',

    // NOTE: your screen collects files (PlatformFile), while the API wants file IDs/URLs.
    // Upload first, then place the returned IDs here. For now, keep empty.
    licenseFiles: const [],
    identityFiles: const [],

    therapeuticApproach: appr.approaches ?? '',
    groupsServed: groups.isEmpty ? [GroupServed.adults] : groups,
    sessionModes: modes.isEmpty ? [SessionMode.online] : modes,

    acceptsEmergencyOrCrisis:
        (appr.crisisResponse ?? '').toLowerCase() == 'yes',
    clientPromptExamples: appr.prompt ?? '',

    rateCentsPerHour: rateCents,
    applicationStatus: ApplicationStatus.submitted,
  );
}

class TherapistApplicationRequest {
  final String userId;
  final String fullName;
  final String dateOfBirth; // ISO: yyyy-MM-dd
  final Gender gender;

  final String residentialAddress;
  final String countryOfPractice;
  final String stateOfPractice;
  final String cityOfPractice;

  final String professionalTitle;
  final int yearsOfExperience;

  final List<String> specializations; // e.g. ["Anxiety"]
  final List<String> languagesSpoken; // e.g. ["English"]

  final List<AvailabilitySlot> availability;

  final ConsultationType consultationType;
  final String highestQualification;
  final String licenseCertNumber;
  final String issuingBody;

  /// Store file IDs (or URLs) you receive from your uploader.
  final List<String> licenseFiles;
  final List<String> identityFiles;

  final String therapeuticApproach; // free text / markdown
  final List<GroupServed> groupsServed;
  final List<SessionMode> sessionModes;

  final bool acceptsEmergencyOrCrisis;
  final String clientPromptExamples;

  /// Cents per hour, e.g. 7900 => $79.00
  final int rateCentsPerHour;

  final ApplicationStatus applicationStatus;

  const TherapistApplicationRequest({
    required this.userId,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.residentialAddress,
    required this.countryOfPractice,
    required this.stateOfPractice,
    required this.cityOfPractice,
    required this.professionalTitle,
    required this.yearsOfExperience,
    required this.specializations,
    required this.languagesSpoken,
    required this.availability,
    required this.consultationType,
    required this.highestQualification,
    required this.licenseCertNumber,
    required this.issuingBody,
    required this.licenseFiles,
    required this.identityFiles,
    required this.therapeuticApproach,
    required this.groupsServed,
    required this.sessionModes,
    required this.acceptsEmergencyOrCrisis,
    required this.clientPromptExamples,
    required this.rateCentsPerHour,
    required this.applicationStatus,
  });

  TherapistApplicationRequest copyWith({
    String? userId,
    String? fullName,
    String? dateOfBirth,
    Gender? gender,
    String? residentialAddress,
    String? countryOfPractice,
    String? stateOfPractice,
    String? cityOfPractice,
    String? professionalTitle,
    int? yearsOfExperience,
    List<String>? specializations,
    List<String>? languagesSpoken,
    List<AvailabilitySlot>? availability,
    ConsultationType? consultationType,
    String? highestQualification,
    String? licenseCertNumber,
    String? issuingBody,
    List<String>? licenseFiles,
    List<String>? identityFiles,
    String? therapeuticApproach,
    List<GroupServed>? groupsServed,
    List<SessionMode>? sessionModes,
    bool? acceptsEmergencyOrCrisis,
    String? clientPromptExamples,
    int? rateCentsPerHour,
    ApplicationStatus? applicationStatus,
  }) {
    return TherapistApplicationRequest(
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      residentialAddress: residentialAddress ?? this.residentialAddress,
      countryOfPractice: countryOfPractice ?? this.countryOfPractice,
      stateOfPractice: stateOfPractice ?? this.stateOfPractice,
      cityOfPractice: cityOfPractice ?? this.cityOfPractice,
      professionalTitle: professionalTitle ?? this.professionalTitle,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      specializations: specializations ?? this.specializations,
      languagesSpoken: languagesSpoken ?? this.languagesSpoken,
      availability: availability ?? this.availability,
      consultationType: consultationType ?? this.consultationType,
      highestQualification: highestQualification ?? this.highestQualification,
      licenseCertNumber: licenseCertNumber ?? this.licenseCertNumber,
      issuingBody: issuingBody ?? this.issuingBody,
      licenseFiles: licenseFiles ?? this.licenseFiles,
      identityFiles: identityFiles ?? this.identityFiles,
      therapeuticApproach: therapeuticApproach ?? this.therapeuticApproach,
      groupsServed: groupsServed ?? this.groupsServed,
      sessionModes: sessionModes ?? this.sessionModes,
      acceptsEmergencyOrCrisis:
          acceptsEmergencyOrCrisis ?? this.acceptsEmergencyOrCrisis,
      clientPromptExamples: clientPromptExamples ?? this.clientPromptExamples,
      rateCentsPerHour: rateCentsPerHour ?? this.rateCentsPerHour,
      applicationStatus: applicationStatus ?? this.applicationStatus,
    );
  }

  /// Serialize to exactly the JSON your API expects.
  Map<String, dynamic> toJson() => {
        "userId": userId,
        "fullName": fullName,
        "dateOfBirth": dateOfBirth,
        "gender": gender.label, // "Female"
        "residentialAddress": residentialAddress,
        "countryOfPractice": countryOfPractice,
        "stateOfPractice": stateOfPractice,
        "cityOfPractice": cityOfPractice,
        "professionalTitle": professionalTitle,
        "yearsOfExperience": yearsOfExperience,
        "specializations": specializations,
        "languagesSpoken": languagesSpoken,
        "availability": availability.map((a) => a.toJson()).toList(),
        "consultationType": consultationType.label, // "Paid"
        "highestQualification": highestQualification,
        "licenseCertNumber": licenseCertNumber,
        "issuingBody": issuingBody,
        "licenseFiles": licenseFiles,
        "identityFiles": identityFiles,
        "therapeuticApproach": therapeuticApproach,
        "groupsServed": groupsServed.map((g) => g.label).toList(),
        "sessionModes": sessionModes.map((s) => s.label).toList(),
        "acceptsEmergencyOrCrisis": acceptsEmergencyOrCrisis,
        "clientPromptExamples": clientPromptExamples,
        "rateCentsPerHour": rateCentsPerHour,
        "applicationStatus": applicationStatus.label,
      };

  factory TherapistApplicationRequest.fromJson(Map<String, dynamic> json) {
    return TherapistApplicationRequest(
      userId: json["userId"] as String,
      fullName: json["fullName"] as String,
      dateOfBirth: json["dateOfBirth"] as String,
      gender: GenderX.fromLabel(json["gender"] as String),
      residentialAddress: json["residentialAddress"] as String,
      countryOfPractice: json["countryOfPractice"] as String,
      stateOfPractice: json["stateOfPractice"] as String,
      cityOfPractice: json["cityOfPractice"] as String,
      professionalTitle: json["professionalTitle"] as String,
      yearsOfExperience: (json["yearsOfExperience"] as num).toInt(),
      specializations:
          (json["specializations"] as List<dynamic>).cast<String>(),
      languagesSpoken:
          (json["languagesSpoken"] as List<dynamic>).cast<String>(),
      availability: (json["availability"] as List<dynamic>)
          .map((e) => AvailabilitySlot.fromJson(e as Map<String, dynamic>))
          .toList(),
      consultationType:
          ConsultationTypeX.fromLabel(json["consultationType"] as String),
      highestQualification: json["highestQualification"] as String,
      licenseCertNumber: json["licenseCertNumber"] as String,
      issuingBody: json["issuingBody"] as String,
      licenseFiles: (json["licenseFiles"] as List<dynamic>).cast<String>(),
      identityFiles: (json["identityFiles"] as List<dynamic>).cast<String>(),
      therapeuticApproach: json["therapeuticApproach"] as String? ?? "",
      groupsServed: (json["groupsServed"] as List<dynamic>)
          .map((e) => GroupServedX.fromLabel(e as String))
          .toList(),
      sessionModes: (json["sessionModes"] as List<dynamic>)
          .map((e) => SessionModeX.fromLabel(e as String))
          .toList(),
      acceptsEmergencyOrCrisis:
          json["acceptsEmergencyOrCrisis"] as bool? ?? false,
      clientPromptExamples: json["clientPromptExamples"] as String? ?? "",
      rateCentsPerHour: (json["rateCentsPerHour"] as num).toInt(),
      applicationStatus:
          ApplicationStatusX.fromLabel(json["applicationStatus"] as String),
    );
  }
}

// ───────────── Nested & enum helpers ─────────────

class AvailabilitySlot {
  final Weekday day; // monday, tuesday, ...
  final String fromTime; // "HH:mm"
  final String toTime; // "HH:mm"

  const AvailabilitySlot({
    required this.day,
    required this.fromTime,
    required this.toTime,
  });

  Map<String, dynamic> toJson() => {
        "day": day.label, // "monday"
        "fromTime": fromTime,
        "toTime": toTime,
      };

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlot(
      day: WeekdayX.fromLabel(json["day"] as String),
      fromTime: json["fromTime"] as String,
      toTime: json["toTime"] as String,
    );
  }
}

// ——— Enums with labels that match the API ———
enum Gender { male, female, nonBinary, preferNotToSay }

extension GenderX on Gender {
  String get label {
    switch (this) {
      case Gender.male:
        return "Male";
      case Gender.female:
        return "Female";
      case Gender.nonBinary:
        return "Non-binary";
      case Gender.preferNotToSay:
        return "Prefer not to say";
    }
  }

  static Gender fromLabel(String v) {
    return {
          "Male": Gender.male,
          "Female": Gender.female,
          "Non-binary": Gender.nonBinary,
          "Prefer not to say": Gender.preferNotToSay,
        }[v] ??
        Gender.preferNotToSay;
  }
}

enum ConsultationType { paid, free }

extension ConsultationTypeX on ConsultationType {
  String get label => this == ConsultationType.paid ? "Paid" : "Free";
  static ConsultationType fromLabel(String v) =>
      v == "Paid" ? ConsultationType.paid : ConsultationType.free;
}

enum GroupServed { children, teens, adults, seniors }

extension GroupServedX on GroupServed {
  String get label {
    switch (this) {
      case GroupServed.children:
        return "Children";
      case GroupServed.teens:
        return "Teens";
      case GroupServed.adults:
        return "Adults";
      case GroupServed.seniors:
        return "Seniors";
    }
  }

  static GroupServed fromLabel(String v) =>
      {
        "Children": GroupServed.children,
        "Teens": GroupServed.teens,
        "Adults": GroupServed.adults,
        "Seniors": GroupServed.seniors,
      }[v] ??
      GroupServed.adults;
}

enum SessionMode { online, physical, chat, video }

extension SessionModeX on SessionMode {
  String get label {
    switch (this) {
      case SessionMode.online:
        return "Online";
      case SessionMode.physical:
        return "Physical";
      case SessionMode.chat:
        return "Chat";
      case SessionMode.video:
        return "Video";
    }
  }

  static SessionMode fromLabel(String v) =>
      {
        "Online": SessionMode.online,
        "Physical": SessionMode.physical,
        "Chat": SessionMode.chat,
        "Video": SessionMode.video,
      }[v] ??
      SessionMode.online;
}

enum ApplicationStatus { submitted, underReview, approved, rejected }

extension ApplicationStatusX on ApplicationStatus {
  String get label {
    switch (this) {
      case ApplicationStatus.submitted:
        return "submitted";
      case ApplicationStatus.underReview:
        return "under_review";
      case ApplicationStatus.approved:
        return "approved";
      case ApplicationStatus.rejected:
        return "rejected";
    }
  }

  static ApplicationStatus fromLabel(String v) =>
      {
        "submitted": ApplicationStatus.submitted,
        "under_review": ApplicationStatus.underReview,
        "approved": ApplicationStatus.approved,
        "rejected": ApplicationStatus.rejected,
      }[v] ??
      ApplicationStatus.submitted;
}

enum Weekday {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday,
}

extension WeekdayX on Weekday {
  String get label => toString().split('.').last; // "monday"
  static Weekday fromLabel(String v) =>
      Weekday.values.firstWhereOrNull((w) => w.label == v.toLowerCase()) ??
      Weekday.monday;
}
