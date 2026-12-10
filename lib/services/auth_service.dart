import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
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

class ApiSession {
  const ApiSession({required this.token, required this.usuario});

  final String token;
  final Map<String, dynamic> usuario;
}

class AuthService {
  static ApiSession? _sessaoCache;
  static String? _firebaseUidCache;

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

    final dados = _processarResposta(response);
    _guardarSessao(dados);
    return dados;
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

    final dadosResposta = _processarResposta(response);
    _guardarSessao(dadosResposta);
    return dadosResposta;
  }

  Future<ApiSession> obterSessaoAtual() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      _sessaoCache = null;
      _firebaseUidCache = null;
      throw AuthApiException(401, 'Faça login para continuar.');
    }

    if (_sessaoCache != null && _firebaseUidCache == firebaseUser.uid) {
      return _sessaoCache!;
    }

    final idToken = await firebaseUser.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw AuthApiException(
        401,
        'Não foi possível obter o token de autenticação.',
      );
    }

    final dados = await loginComFirebase(idToken);
    final token = dados['token'];
    final usuario = dados['usuario'];
    if (token is! String || token.isEmpty || usuario is! Map<String, dynamic>) {
      throw const FormatException(
        'A API não retornou uma sessão válida para o usuário.',
      );
    }

    return ApiSession(token: token, usuario: usuario);
  }

  void _guardarSessao(Map<String, dynamic> dados) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final token = dados['token'];
    final usuario = dados['usuario'];
    if (uid == null ||
        token is! String ||
        token.isEmpty ||
        usuario is! Map<String, dynamic>) {
      return;
    }

    _firebaseUidCache = uid;
    _sessaoCache = ApiSession(token: token, usuario: usuario);
  }

  Future<Map<String, dynamic>> obterPerfilAtual(ApiSession sessao) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${sessao.token}',
      },
    );

    return _processarResposta(response);
  }

  Future<void> sair() async {
    await FirebaseAuth.instance.signOut();
    _sessaoCache = null;
    _firebaseUidCache = null;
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
    } on FormatException {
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
