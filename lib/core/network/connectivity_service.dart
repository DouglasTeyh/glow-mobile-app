import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkStatus { online, offline }

abstract interface class ConnectivityService {
  Stream<NetworkStatus> get changes;

  Future<NetworkStatus> current();
}

final class ConnectivityPlusService implements ConnectivityService {
  ConnectivityPlusService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<NetworkStatus> get changes =>
      _connectivity.onConnectivityChanged.map(_map);

  @override
  Future<NetworkStatus> current() async =>
      _map(await _connectivity.checkConnectivity());

  NetworkStatus _map(List<ConnectivityResult> results) {
    if (results.isEmpty || results.contains(ConnectivityResult.none)) {
      return NetworkStatus.offline;
    }
    return NetworkStatus.online;
  }
}
