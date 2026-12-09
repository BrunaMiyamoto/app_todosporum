class AprendaSobre {
  final int id;
  final String autor;
  final String titulo;
  final String resumo;
  final String conteudo;
  final String? imagem;
  final String? videos;
  final String tipo;
  final int usuarioId;
  final DateTime createdAt;

  AprendaSobre({
    required this.id,
    required this.autor,
    required this.titulo,
    required this.resumo,
    required this.conteudo,
    required this.imagem,
    required this.videos,
    required this.tipo,
    required this.usuarioId,
    required this.createdAt,
  });

  factory AprendaSobre.fromJson(Map<String, dynamic> json) {
    return AprendaSobre(
      id: json["id"],
      autor: json["autor"],
      titulo: json["titulo"],
      resumo: json["resumo"],
      conteudo: json["conteudo"],
      imagem: json["imagem"],
      videos: json["videos"],
      tipo: json["tipo"],
      usuarioId: json["usuario_id"],
      createdAt: DateTime.parse(json["created_at"]),
    );
  }

  bool get isVideo {
    final tipoNormalizado = tipo.trim().toLowerCase().replaceAll('í', 'i');
    return tipoNormalizado.startsWith('video');
  }

  String get dataFormatada {
    final dia = createdAt.day.toString().padLeft(
      2,
      "0",
    );
    final mes = createdAt.month.toString().padLeft(2, '0');
    final ano = createdAt.year.toString();
    return '$dia/$mes/$ano';
  }
}
