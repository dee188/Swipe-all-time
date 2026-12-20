class AddPayState {
  final String? bank;
  final String accountNumber;
  final String? accountName;
  final bool verifying;
  final bool submitting;

  const AddPayState({
    this.bank,
    this.accountNumber = '',
    this.accountName,
    this.verifying = false,
    this.submitting = false,
  });

  bool get canVerify => (bank != null) && accountNumber.length >= 10;
  bool get isVerified => (accountName != null && accountName!.isNotEmpty);
  bool get canSubmit => isVerified && !submitting;

  AddPayState copyWith({
    String? bank,
    String? accountNumber,
    String? accountName,
    bool? verifying,
    bool? submitting,
  }) {
    return AddPayState(
      bank: bank ?? this.bank,
      accountNumber: accountNumber ?? this.accountNumber,
      accountName: accountName,
      verifying: verifying ?? this.verifying,
      submitting: submitting ?? this.submitting,
    );
  }
}
