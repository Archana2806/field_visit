import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkQuality { strong, weak, offline }

class ConnectivityService {
  ConnectivityService({
    Connectivity? connectivity,
    Stream<NetworkQuality>? qualityChangesOverride,
    Future<NetworkQuality> Function()? qualityReader,
  })  : _connectivity = connectivity ?? Connectivity(),
        _qualityChangesOverride = qualityChangesOverride,
        _qualityReader = qualityReader;

  final Connectivity _connectivity;
  final Stream<NetworkQuality>? _qualityChangesOverride;
  final Future<NetworkQuality> Function()? _qualityReader;

  Stream<NetworkQuality> get qualityChanges => _qualityChangesOverride ??
      _connectivity.onConnectivityChanged.map(_qualityFor);

  Future<NetworkQuality> get quality async {
    if (_qualityReader != null) return await _qualityReader();
    return _qualityFor(await _connectivity.checkConnectivity());
  }

  Future<bool> get isOnline async => await quality != NetworkQuality.offline;

  NetworkQuality _qualityFor(List<ConnectivityResult> results) {
    if (results.isEmpty || results.every((result) => result == ConnectivityResult.none)) {
      return NetworkQuality.offline;
    }
    // connectivity_plus reports transport type, not measured signal strength.
    // Wi-Fi/Ethernet are presented as strong; mobile data as weak.
    if (results.any((result) =>
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet)) {
      return NetworkQuality.strong;
    }
    return NetworkQuality.weak;
  }
}
