/// ----------------- Models -----------------
library;

enum SessionStatus { pending, active }

class TherapySession {
  final String therapistName;
  final String mode;
  final String date;
  final SessionStatus status;

  TherapySession({
    required this.therapistName,
    required this.mode,
    required this.date,
    required this.status,
  });
}

class PaymentMethod {
  final String holder;
  final String account;
  final String bank;

  PaymentMethod({
    required this.holder,
    required this.account,
    required this.bank,
  });
}
