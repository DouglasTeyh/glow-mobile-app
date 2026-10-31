import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_providers.dart';
import '../../data/repositories/supabase_payment_repository.dart';
import '../../domain/repositories/payment_repository.dart';
import '../../domain/usecases/create_pix_charge.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => SupabasePaymentRepository(ref.watch(supabaseClientProvider)),
);

final createPixChargeProvider = Provider<CreatePixCharge>(
  (ref) => CreatePixCharge(ref.watch(paymentRepositoryProvider)),
);
