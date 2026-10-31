abstract interface class CheckinRepository {
  Future<void> validateCheckin(String qrPayload);
}
