import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_post_req.dart';

TherapistUpdateRequest buildTherapistUpdateRequest(WidgetRef ref) {
  final p = ref.read(personalProfileProvider);
  final prof = ref.read(professionalInfoProvider);

  final timeFormatter = DateFormat.Hm(); // → "HH:mm"

  /// Normalize 12-hour or 24-hour input into "HH:mm"
  String normalizeTo24Hour(String raw) {
    if (raw.isEmpty) return raw;
    try {
      final parsed12 = DateFormat("hh:mma").parse(raw.toUpperCase());
      return timeFormatter.format(parsed12);
    } catch (_) {
      try {
        final parsed24 = DateFormat.Hm().parse(raw);
        return timeFormatter.format(parsed24);
      } catch (_) {
        return raw; // fallback
      }
    }
  }

  // Format DOB to yyyy-MM-dd
  String? fmtDob() {
    final d = p.dob;
    if (d == null) return null;
    return "${d.year.toString().padLeft(4, '0')}-"
        "${d.month.toString().padLeft(2, '0')}-"
        "${d.day.toString().padLeft(2, '0')}";
  }

  // Availability slots
  List<AvailabilitySlot>? availability() {
    final rows = prof.availability
        .where((d) =>
            d.enabled &&
            (d.from?.isNotEmpty ?? false) &&
            (d.to?.isNotEmpty ?? false))
        .toList();

    if (rows.isEmpty) return null;

    return rows
        .map(
          (d) => AvailabilitySlot(
            day: WeekdayX.fromLabel(d.day.toLowerCase()),
            fromTime: normalizeTo24Hour(d.from!),
            toTime: normalizeTo24Hour(d.to!),
          ),
        )
        .toList();
  }

  // Normalize gender enum
  Gender? gender() => p.gender == null ? null : GenderX.fromLabel(p.gender!);

  return TherapistUpdateRequest(
    therapistId: HiveStorage.userId,
    fullName: _nz(p.fullName),
    dateOfBirth: fmtDob(),
    gender: gender(),
    availability: availability(),
  );
}

/// Null → empty
String? _nz(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

class TherapistUpdateRequest {
  final String? therapistId;
  final String? fullName;
  final String? dateOfBirth;
  final Gender? gender;
  final List<AvailabilitySlot>? availability;

  const TherapistUpdateRequest({
    this.therapistId,
    this.fullName,
    this.dateOfBirth,
    this.gender,
    this.availability,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (therapistId != null) data["therapistId"] = therapistId;
    if (fullName != null) data["fullName"] = fullName;
    if (dateOfBirth != null) data["dateOfBirth"] = dateOfBirth;
    if (gender != null) data["gender"] = gender!.label;
    if (availability != null) {
      data["availability"] = availability!.map((e) => e.toJson()).toList();
    }
    return data;
  }

  factory TherapistUpdateRequest.fromJson(Map<String, dynamic> json) {
    return TherapistUpdateRequest(
      therapistId: json["therapistId"] as String?,
      fullName: json["fullName"] as String?,
      dateOfBirth: json["dateOfBirth"] as String?,
      gender: json["gender"] != null ? GenderX.fromLabel(json["gender"]) : null,
      availability: json["availability"] != null
          ? (json["availability"] as List<dynamic>)
              .map((e) => AvailabilitySlot.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }
}

class AvailabilitySlot {
  final Weekday day;
  final String fromTime;
  final String toTime;

  const AvailabilitySlot({
    required this.day,
    required this.fromTime,
    required this.toTime,
  });

  Map<String, dynamic> toJson() => {
        "day": day.label,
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
