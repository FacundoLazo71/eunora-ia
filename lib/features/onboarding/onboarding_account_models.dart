enum EunoraAccountMode { email, google, anonymous }

class EunoraOnboardingAccountResult {
  const EunoraOnboardingAccountResult({
    required this.mode,
    this.displayName,
    this.email,
  });

  final EunoraAccountMode mode;
  final String? displayName;
  final String? email;
}

