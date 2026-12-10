import 'dart:convert';
import 'dart:typed_data';

import 'package:app_todosporum/model/aprenda_post.dart';
import 'package:app_todosporum/services/auth_service.dart';
import 'package:http/http.dart' as http;

class AprendaPostService {
  static String get baseUrl => AuthService.baseUrl;

  Future<bool> usuarioAtualEhAdmin() async {
    try {
      final authService = AuthService();
      final sessao = await authService.obterSessaoAtual();
      final usuario = await authService.obterPerfilAtual(sessao);
      return usuario['perfil']?.toString().trim().toLowerCase() == 'admin';
    } on AuthApiException catch (error) {
      if (error.statusCode == 401) return false;
      rethrow;
    }
  }

  Future<String> _getTokenAdmin() async {
    final authService = AuthService();
    final sessao = await authService.obterSessaoAtual();
    final usuario = await authService.obterPerfilAtual(sessao);
    if (usuario['perfil']?.toString().trim().toLowerCase() != 'admin') {
      throw Exception(
        'Apenas usuários administradores podem alterar conteúdos.',
      );
    }

    return sessao.token;
  }

  Future<List<AprendaSobre>> getAprendaSobre() async {
    final resposta = await http.get(
      Uri.parse('$baseUrl/aprendasobre'),
      headers: const {'Accept': 'application/json'},
    );

    if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
      throw Exception(
        'Não foi possível carregar os conteúdos (HTTP ${resposta.statusCode}).',
      );
    }

    final dynamic dados = jsonDecode(resposta.body);
    if (dados is! List) {
      throw const FormatException(
        'A API retornou um formato inválido para os conteúdos.',
      );
    }

    return dados.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException(
          'A API retornou um conteúdo em formato inválido.',
        );
      }

      return AprendaSobre.fromJson(item);
    }).toList();
  }

  Future<void> criarAprendaSobre({
    required String autor,
    required String titulo,
    required String resumo,
    required String conteudo,
    required String tipo,
    String? videoUrl,
    Uint8List? imagemBytes,
    String? imagemNome,
    Uint8List? videoBytes,
    String? videoNome,
  }) async {
    final token = await _getTokenAdmin();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/aprendasobre'),
    );

    await _adicionarCampos(
      request,
      autor: autor,
      titulo: titulo,
      resumo: resumo,
      conteudo: conteudo,
      tipo: tipo,
      videoUrl: videoUrl,
      imagemBytes: imagemBytes,
      imagemNome: imagemNome,
      videoBytes: videoBytes,
      videoNome: videoNome,
    );
    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    final resposta = await request.send();
    final corpoResposta = await resposta.stream.bytesToString();
    _validarResposta(resposta.statusCode, corpoResposta);
  }

  Future<void> editarAprendaSobre({
    required int id,
    required String autor,
    required String titulo,
    required String resumo,
    required String conteudo,
    required String tipo,
    String? videoUrl,
    Uint8List? imagemBytes,
    String? imagemNome,
    Uint8List? videoBytes,
    String? videoNome,
  }) async {
    final token = await _getTokenAdmin();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/aprendasobre/$id'),
    );
    request.fields['_method'] = 'PUT';

    await _adicionarCampos(
      request,
      autor: autor,
      titulo: titulo,
      resumo: resumo,
      conteudo: conteudo,
      tipo: tipo,
      videoUrl: videoUrl,
      imagemBytes: imagemBytes,
      imagemNome: imagemNome,
      videoBytes: videoBytes,
      videoNome: videoNome,
    );
    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    final resposta = await request.send();
    final corpoResposta = await resposta.stream.bytesToString();
    _validarResposta(resposta.statusCode, corpoResposta);
  }

  Future<void> excluirAprendaSobre(int id) async {
    final token = await _getTokenAdmin();
    final resposta = await http.delete(
      Uri.parse('$baseUrl/aprendasobre/$id'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    _validarResposta(resposta.statusCode, resposta.body);
  }

  Future<void> _adicionarCampos(
    http.MultipartRequest request, {
    required String autor,
    required String titulo,
    required String resumo,
    required String conteudo,
    required String tipo,
    String? videoUrl,
    Uint8List? imagemBytes,
    String? imagemNome,
    Uint8List? videoBytes,
    String? videoNome,
  }) async {
    request.fields.addAll({
      'autor': autor,
      'titulo': titulo,
      'resumo': resumo,
      'conteudo': conteudo,
      'tipo': tipo,
    });

    if (imagemBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'imagem',
          imagemBytes,
          filename: imagemNome ?? 'imagem.jpg',
        ),
      );
    }

    if (videoBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'videos',
          videoBytes,
          filename: videoNome ?? 'video.mp4',
        ),
      );
    } else {
      request.fields['videos'] = videoUrl?.trim() ?? '';
    }
  }

  void _validarResposta(int statusCode, String corpoResposta) {
    if (statusCode >= 200 && statusCode < 300) return;

    var mensagem = 'Não foi possível concluir a operação (HTTP $statusCode).';
    try {
      final dados = jsonDecode(corpoResposta);
      if (dados is Map<String, dynamic>) {
        mensagem =
            dados['mensagem']?.toString() ??
            dados['message']?.toString() ??
            mensagem;

        final erros = dados['errors'];
        if (erros is Map && erros.isNotEmpty) {
          final primeiroErro = erros.values.first;
          if (primeiroErro is List && primeiroErro.isNotEmpty) {
            mensagem = primeiroErro.first.toString();
          }
        }
      }
    } on FormatException {
      // Keep the HTTP status message when the server does not return JSON.
    }

    throw Exception(mensagem);
  }

  String getMediaUrl(String caminho) {
    final mediaUri = Uri.tryParse(caminho);
    if (mediaUri != null && mediaUri.hasScheme) {
      return mediaUri.toString();
    }

    final caminhoRelativo = caminho.replaceFirst(RegExp(r'^/+'), '');
    final apiUri = Uri.parse(baseUrl);
    final servidorUri = apiUri.replace(path: '');
    if (!caminhoRelativo.contains('/')) {
      return servidorUri.resolve('/assets/img/$caminhoRelativo').toString();
    }
    final caminhoStorage = caminhoRelativo.startsWith('storage/')
        ? '/$caminhoRelativo'
        : '/storage/$caminhoRelativo';

    return servidorUri.resolve(caminhoStorage).toString();
  }

  String getImagemUrl(String caminho) => getMediaUrl(caminho);
}
