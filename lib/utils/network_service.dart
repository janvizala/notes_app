import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:demo/services/sync_service.dart';
import 'toast_util.dart';

class NetworkService {
  static final Connectivity _connectivity = Connectivity();
  static bool _isOffline = false;

  static Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }
static void startListening() {
  _connectivity.onConnectivityChanged.listen((_) async {

    await Future.delayed(Duration(seconds: 1)); 

    bool internet = await hasInternet();

    if (!internet && !_isOffline) {
      _isOffline = true;
      ToastUtil.show("No Internet Connection");
    } else if (internet && _isOffline) {
      _isOffline = false;
      ToastUtil.show("Back Online");

      await SyncService.processQueue();
    }
  });
}
}