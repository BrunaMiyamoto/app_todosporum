import 'package:app_todosporum/model/aprenda_post.dart';
import 'package:app_todosporum/services/aprenda_post_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AprendaSobre', () {
    AprendaSobre criarConteudo(String tipo) {
      return AprendaSobre.fromJson({
        'id': 1,
        'autor': 'Autoria',
        'titulo': 'Conteúdo',
        'resumo': 'Resumo',
        'conteudo': 'Texto',
        'imagem': null,
        'videos': null,
        'tipo': tipo,
        'usuario_id': 2,
        'created_at': '2026-12-07T10:00:00.000000Z',
      });
    }

    test('reconhece os tipos de vídeo com e sem acento', () {
      expect(criarConteudo('Vídeo').isVideo, isTrue);
      expect(criarConteudo('videos').isVideo, isTrue);
      expect(criarConteudo('Artigo').isVideo, isFalse);
    });
  });

  test('resolve caminhos relativos e preserva URLs absolutas de mídia', () {
    final service = AprendaPostService();
    final urlAbsoluta = 'https://exemplo.com/video.mp4';

    expect(
      service.getMediaUrl('posts/capa.jpg'),
      '${Uri.parse(AprendaPostService.baseUrl).origin}/storage/posts/capa.jpg',
    );
    expect(service.getMediaUrl(urlAbsoluta), urlAbsoluta);
    expect(
      service.getMediaUrl('photo-1541872703-74c5e44368f9.avif'),
      '${Uri.parse(AprendaPostService.baseUrl).origin}/assets/img/photo-1541872703-74c5e44368f9.avif',
    );
  });
}
