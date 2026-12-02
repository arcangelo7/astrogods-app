import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import '../models/user.dart';
import 'api_client.dart';

class OpenRouterModel {
  final String id;
  final String name;
  final String provider;
  final double inputPricePerMillion;
  final double outputPricePerMillion;
  final double readingCost;
  final DateTime released;

  const OpenRouterModel({
    required this.id,
    required this.name,
    required this.provider,
    required this.inputPricePerMillion,
    required this.outputPricePerMillion,
    required this.readingCost,
    required this.released,
  });

  factory OpenRouterModel.fromJson(
    Map<String, dynamic> json,
  ) => OpenRouterModel(
    id: json['id'] as String,
    name: json['name'] as String,
    provider: json['provider'] as String,
    inputPricePerMillion: (json['input_price_per_million'] as num).toDouble(),
    outputPricePerMillion: (json['output_price_per_million'] as num).toDouble(),
    readingCost: (json['reading_cost'] as num).toDouble(),
    released: DateTime.fromMillisecondsSinceEpoch(
      (json['created'] as int) * 1000,
    ),
  );
}

class OpenRouterModels {
  final List<OpenRouterModel> models;
  final String recommended;

  const OpenRouterModels({required this.models, required this.recommended});
}

class _Callback {
  final String url;
  final String scheme;

  const _Callback(this.url, this.scheme);
}

class OpenRouterService {
  static const _appScheme = 'astrogods';
  static const _desktopCallback = 'http://localhost:43823';

  final ApiClient _apiClient = ApiClient();

  Future<OpenRouterModels> getModels() async {
    final response = await _apiClient.get('/openrouter/models');
    return OpenRouterModels(
      models: [
        for (final model in response['models'] as List<dynamic>)
          OpenRouterModel.fromJson(model as Map<String, dynamic>),
      ],
      recommended: response['recommended'] as String,
    );
  }

  /// Returns null when the user closes the OpenRouter page without authorizing.
  Future<User?> connect() async {
    final verifier = _codeVerifier();
    final callback = _callback();
    final authorizationUrl = Uri.https('openrouter.ai', '/auth', {
      'callback_url': callback.url,
      'code_challenge': _codeChallenge(verifier),
      'code_challenge_method': 'S256',
      'key_label': 'AstroGods',
    });

    final String result;
    try {
      result = await FlutterWebAuth2.authenticate(
        url: authorizationUrl.toString(),
        callbackUrlScheme: callback.scheme,
        options: const FlutterWebAuth2Options(useWebview: false),
      );
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') return null;
      rethrow;
    }

    final code = Uri.parse(result).queryParameters['code'];
    if (code == null) return null;
    final response = await _apiClient.post(
      '/openrouter/connection',
      body: {'code': code, 'code_verifier': verifier},
    );
    return User.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<User> chooseModel(String modelId) async {
    final response = await _apiClient.put(
      '/openrouter/model',
      body: {'model': modelId},
    );
    return User.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<User> disconnect() async {
    final response = await _apiClient.delete('/openrouter/connection');
    return User.fromJson(response['user'] as Map<String, dynamic>);
  }

  _Callback _callback() {
    if (kIsWeb) {
      return _Callback('${Uri.base.origin}/auth.html', _appScheme);
    }
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return const _Callback(_desktopCallback, _desktopCallback);
    }
    return _Callback('${ApiClient.baseUrl}/openrouter/callback', _appScheme);
  }

  String _codeVerifier() {
    final random = Random.secure();
    return _base64Url(List.generate(32, (_) => random.nextInt(256)));
  }

  String _codeChallenge(String verifier) =>
      _base64Url(sha256.convert(utf8.encode(verifier)).bytes);

  String _base64Url(List<int> bytes) =>
      base64UrlEncode(bytes).replaceAll('=', '');
}
