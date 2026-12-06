/// Thrown when the user dismisses the Google account sheet.
///
/// Lives in the domain layer so the UI can catch it without importing the
/// Firebase implementation.
class SignInCancelledException implements Exception {
  const SignInCancelledException();

  @override
  String toString() => 'SignInCancelledException';
}
