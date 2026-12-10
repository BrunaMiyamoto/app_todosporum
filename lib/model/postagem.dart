class Postagem {
  const Postagem({
    required this.id,
    required this.titulo,
    required this.categorias,
    required this.conteudo,
    required this.usuarioId,
    required this.tags,
    this.autor,
    this.createdAt,
  });

  final int id;
  final String titulo;
  final String categorias;
  final String conteudo;
  final int usuarioId;
  final List<String> tags;
  final String? autor;
  final DateTime? createdAt;

  String get categoriaLabel {
    final categoria = categorias.trim().toLowerCase();
    if (categoria.startsWith('reclam')) return 'Reclamações';
    if (categoria.startsWith('duv')) return 'Dúvidas';
    return 'Projetos';
  }

  bool hasTag(String value) {
    final filtro = _normalize(value);
    return tags.any((tag) => _normalize(tag) == filtro);
  }

  factory Postagem.fromJson(Map<String, dynamic> json) {
    final tagsJson = json['tags'];
    final tags = tagsJson is List
        ? tagsJson
              .map((tag) {
                if (tag is Map<String, dynamic>) {
                  return tag['nome']?.toString() ?? '';
                }
                return tag.toString();
              })
              .where(
                (tag) => tag.trim().isNotEmpty && !_isCategoryTag(tag),
              )
              .toList()
        : <String>[];
    final usuario = json['usuario'];
    final usuarioJson = usuario is Map<String, dynamic> ? usuario : null;
    final createdAtValue = json['created_at']?.toString();

    return Postagem(
      id: _toInt(json['id']),
      titulo: json['titulo']?.toString() ?? '',
      categorias: json['categorias']?.toString() ?? '',
      conteudo: json['conteudo']?.toString() ?? '',
      usuarioId: _toInt(json['usuario_id']),
      tags: tags,
      autor:
          usuarioJson?['nome_usuario']?.toString() ??
          usuarioJson?['nome']?.toString(),
      createdAt: createdAtValue == null
          ? null
          : DateTime.tryParse(createdAtValue),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _isCategoryTag(String value) {
    const categoryTags = {
      'projetos',
      'reclamacao',
      'reclamacoes',
      'duvida',
      'duvidas',
    };
    return categoryTags.contains(_normalize(value));
  }

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[áàâãä]'), 'a')
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[íìîï]'), 'i')
      .replaceAll(RegExp('[óòôõö]'), 'o')
      .replaceAll(RegExp('[úùûü]'), 'u')
      .replaceAll('ç', 'c');
}
