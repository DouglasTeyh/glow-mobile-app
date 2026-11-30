import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../features/history/presentation/screens/history_receipts_screen.dart';

/// Locks the app into a read-only Reservations view whenever internet
/// connectivity is unavailable, preventing navigation until reconnected.
class OfflineReservationsGate extends StatefulWidget {
  const OfflineReservationsGate({super.key, required this.child});

  final Widget child;

  @override
  State<OfflineReservationsGate> createState() =>
      _OfflineReservationsGateState();
}

class _OfflineReservationsGateState extends State<OfflineReservationsGate> {
  bool _isOnline = true;
  bool _isChecking = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      _checkConnectivity();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    if (_isChecking) return;
    _isChecking = true;
    bool online = false;
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 2));
      online = result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      online = false;
    } finally {
      _isChecking = false;
    }
    if (mounted && online != _isOnline) {
      setState(() => _isOnline = online);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isOnline) return widget.child;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF242424),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.wifi_off_rounded,
                          color: Color(0xFFB8EB0E),
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Sem conexão com a internet',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Modo de consulta ativo: veja suas reservas enquanto aguarda a reconexão.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _checkConnectivity,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFB8EB0E),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Tentar reconectar',
                          style: TextStyle(
                            color: Color(0xFF242424),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(
                child: HistoryReceiptsScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
