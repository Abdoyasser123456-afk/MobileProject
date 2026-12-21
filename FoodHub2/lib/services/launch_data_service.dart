import 'package:flutter/services.dart';

class LaunchDataService {
  static const MethodChannel _channel =
  MethodChannel('com.example.foofhub/launch_data');

  static Future<Map<String, dynamic>> getLaunchData() async {
    final data =
    await _channel.invokeMapMethod<String, dynamic>('getLaunchData');

    return data ?? <String, dynamic>{};
  }
}