import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectionChanged;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;
  final http.Client _client;

  NetworkInfoImpl({Connectivity? connectivity, http.Client? client})
      : _connectivity = connectivity ?? Connectivity(),
        _client = client ?? http.Client();

  @override
  Future<bool> get isConnected async {
    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface = results.any((r) => r != ConnectivityResult.none);
      if (!hasInterface) return false;
      return await _pingInternet();
    } catch (_) {
      return await _pingInternet();
    }
  }

  @override
  Stream<bool> get onConnectionChanged async* {
    yield await isConnected;

    final controller = StreamController<bool>();
    Future<void> emitStatus() async {
      if (controller.isClosed) return;
      controller.add(await isConnected);
    }

    final sub = _connectivity.onConnectivityChanged.listen((_) {
      emitStatus();
    });

    Timer? timer;
    if (kIsWeb) {
      timer = Timer.periodic(const Duration(seconds: 10), (_) {
        emitStatus();
      });
    }

    controller.onCancel = () {
      sub.cancel();
      timer?.cancel();
    };

    yield* controller.stream.distinct();
  }

  Future<bool> _pingInternet() async {
    try {
      final response = await _client
          .get(Uri.parse('https://dns.google/resolve?name=example.com'))
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
