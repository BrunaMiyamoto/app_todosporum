import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

class AuthApiException implements Exception {
  final int statusCode;
  final String message;

  AuthApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class AuthService {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  Future<Map<String, dynamic>> loginComFirebase(String idToken) async {
    final response = await http.post(
      Uri.parse('$baseUrl/firebase-login'),
      headers: _headers,
      body: jsonEncode({'id_token': idToken}),
    );

    return _processarResposta(response);
  }

  Future<Map<String, dynamic>> registrarComFirebase({
    required String idToken,
    required Map<String, dynamic> dados,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/firebase-register'),
      headers: _headers,
      body: jsonEncode({'id_token': idToken, ...dados}),
    );

    return _processarResposta(response);
  }

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Map<String, dynamic> _processarResposta(http.Response response) {
    Map<String, dynamic> dados;

    try {
      final decoded = jsonDecode(response.body);
      dados = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      throw AuthApiException(
        response.statusCode,
        'O servidor retornou uma resposta inválida.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return dados;
    }

    String mensagem =
        dados['mensagem']?.toString() ??
        'Não foi possível concluir a operação.';

    if (dados['errors'] is Map) {
      final erros = dados['errors'] as Map;
      if (erros.isNotEmpty) {
        final primeiroErro = erros.values.first;
        if (primeiroErro is List && primeiroErro.isNotEmpty) {
          mensagem = primeiroErro.first.toString();
        }
      }
    }

    throw AuthApiException(response.statusCode, mensagem);
  }
}
