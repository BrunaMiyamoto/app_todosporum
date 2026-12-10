import 'dart:convert';

import 'package:app_todosporum/model/postagem.dart';
import 'package:app_todosporum/services/auth_service.dart';
import 'package:http/http.dart' as http;

class PostagensService {
  final AuthService _authService = AuthService();

  static String get baseUrl => AuthService.baseUrl;

  Future<List<Postagem>> getPostagens() async {
    final response = await http.get(
      Uri.parse('$baseUrl/postagens'),
      headers: const {'Accept': 'application/json'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Não foi possível carregar as postagens (HTTP ${response.statusCode}).',
      );
    }

    final dynamic data = jsonDecode(response.body);
    if (data is! List) {
      throw const FormatException(
        'A API retornou um formato inválido para as postagens.',
      );
    }

    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException(
          'A API retornou uma postagem em formato inválido.',
        );
      }
      return Postagem.fromJson(item);
    }).toList();
  }

  Future<List<Postagem>> getMinhasPostagens() async {
    final sessao = await _authService.obterSessaoAtual();
    final usuarioId = int.tryParse(sessao.usuario['id']?.toString() ?? '');
    if (usuarioId == null) {
      throw const FormatException(
        'A API não retornou o identificador do usuário.',
      );
    }

    final postagens = await getPostagens();
    return postagens.where((postagem) => postagem.usuarioId == usuarioId).toList();
  }

  Future<ApiSession> _validarPermissao(int autorId) async {
    final sessao = await _authService.obterSessaoAtual();
    final usuario = await _authService.obterPerfilAtual(sessao);
    final usuarioId = int.tryParse(usuario['id']?.toString() ?? '');
    final ehAdmin =
        usuario['perfil']?.toString().trim().toLowerCase() == 'admin';
    if (usuarioId != autorId && !ehAdmin) {
      throw AuthApiException(
        403,
        'Você só pode alterar suas próprias postagens.',
      );
    }

    return sessao;
  }

  Future<void> criarPostagem({
    required String titulo,
    required String categorias,
    required String conteudo,
    required List<String> tags,
  }) async {
    final sessao = await _authService.obterSessaoAtual();
    final response = await http.post(
      Uri.parse('$baseUrl/postagens'),
      headers: _headers(sessao.token),
      body: jsonEncode({
        'titulo': titulo,
        'categorias': categorias,
        'conteudo': conteudo,
        'tags': tags,
      }),
    );
    _validarResposta(response);
  }

  Future<void> editarPostagem({
    required int id,
    required int autorId,
    required String titulo,
    required String categorias,
    required String conteudo,
    required List<String> tags,
  }) async {
    final sessao = await _validarPermissao(autorId);
    final response = await http.put(
      Uri.parse('$baseUrl/postagens/$id'),
      headers: _headers(sessao.token),
      body: jsonEncode({
        'titulo': titulo,
        'categorias': categorias,
        'conteudo': conteudo,
        'tags': tags,
      }),
    );
    _validarResposta(response);
  }

  Future<void> excluirPostagem({required int id, required int autorId}) async {
    final sessao = await _validarPermissao(autorId);
    final response = await http.delete(
      Uri.parse('$baseUrl/postagens/$id'),
      headers: _headers(sessao.token),
    );
    _validarResposta(response);
  }

  Map<String, String> _headers(String token) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  void _validarResposta(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    var mensagem =
        'Não foi possível concluir a operação (HTTP ${response.statusCode}).';
    try {
      final dynamic data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) {
        mensagem =
            data['mensagem']?.toString() ??
            data['message']?.toString() ??
            mensagem;
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            mensagem = firstError.first.toString();
          }
        }
      }
    } on FormatException {
      // Retain the HTTP status message for non-JSON API responses.
    }
    throw Exception(mensagem);
  }
}
