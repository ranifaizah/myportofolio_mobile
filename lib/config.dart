import 'package:flutter/foundation.dart';

const _configuredUrl = String.fromEnvironment('API_BASE_URL');
final String apiBaseUrl = _configuredUrl.isNotEmpty
    ? _configuredUrl
    : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? 'http://10.0.2.2:8000'
          : 'http://localhost:8000');
