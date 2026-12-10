import 'package:app_todosporum/model/postagem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converte os dados da API e mapeia categoria e tags', () {
    final postagem = Postagem.fromJson({
      'id': 12,
      'titulo': 'Projeto comunitário',
      'categorias': 'reclamacao',
      'conteudo': 'Descrição',
      'usuario_id': 7,
      'tags': [
        {'id': 2, 'nome': 'Infraestrutura'},
        {'id': 3, 'nome': 'Educação'},
        {'id': 4, 'nome': 'reclamacao'},
        {'id': 5, 'nome': 'Reclamações'},
      ],
      'usuario': {'nome': 'Bruna'},
      'created_at': '2026-12-09T12:00:00.000000Z',
    });

    expect(postagem.id, 12);
    expect(postagem.categoriaLabel, 'Reclamações');
    expect(postagem.tags, ['Infraestrutura', 'Educação']);
    expect(postagem.hasTag('EDUCACAO'), isTrue);
    expect(postagem.hasTag('Reclamações'), isFalse);
    expect(postagem.autor, 'Bruna');
    expect(postagem.usuarioId, 7);
  });

  test('aceita postagens sem tags nem usuário carregado', () {
    final postagem = Postagem.fromJson({
      'id': 3,
      'titulo': 'Dúvida sobre o projeto',
      'categorias': 'duvida',
      'conteudo': 'Descrição',
      'usuario_id': 2,
    });

    expect(postagem.categoriaLabel, 'Dúvidas');
    expect(postagem.tags, isEmpty);
    expect(postagem.autor, isNull);
  });
}
