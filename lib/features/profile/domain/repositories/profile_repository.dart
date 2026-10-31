import '../entities/counter_qr_code.dart';

abstract interface class ProfileRepository {
  Future<CounterQrCode> generateCounterQrCode(String establishmentId);

  Future<void> updatePixKey({required String userId, required String pixKey});
}
