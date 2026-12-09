import 'dart:convert';

import 'package:app_todosporum/model/aprenda_post.dart';
import 'package:app_todosporum/services/auth_service.dart';
import 'package:http/http.dart' as http;

class AprendaPostService {
  static String get baseUrl => AuthService.baseUrl;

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

  String getMediaUrl(String caminho) {
    final mediaUri = Uri.tryParse(caminho);
    if (mediaUri != null && mediaUri.hasScheme) {
      return mediaUri.toString();
    }

    final caminhoRelativo = caminho.replaceFirst(RegExp(r'^/+'), '');
    final caminhoStorage = caminhoRelativo.startsWith('storage/')
        ? '/$caminhoRelativo'
        : '/storage/$caminhoRelativo';
    final apiUri = Uri.parse(baseUrl);
    final servidorUri = apiUri.replace(path: '');

    return servidorUri.resolve(caminhoStorage).toString();
  }

  String getImagemUrl(String caminho) => getMediaUrl(caminho);
}
