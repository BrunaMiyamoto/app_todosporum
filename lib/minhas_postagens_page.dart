import 'package:app_todosporum/model/postagem.dart';
import 'package:app_todosporum/services/postagens_service.dart';
import 'package:flutter/material.dart';

const _forumTags = [
  'Educação',
  'Infraestrutura',
  'Sustentabilidade',
  'Política',
  'Tecnologia',
  'Cidadania',
  'Saúde',
  'Lazer',
  'Segurança Pública',
  'Empregabilidade e Renda',
  'Administração Pública',
  'Transporte',
  'Direitos Humanos e Inclusão',
  'Planejamento e Orçamento',
];

const _forumCategories = {
  'Projetos': 'projetos',
  'Reclamações': 'reclamacao',
  'Dúvidas': 'duvida',
};

class MinhasPostagensPage extends StatefulWidget {
  const MinhasPostagensPage({super.key});

  @override
  State<MinhasPostagensPage> createState() => _MinhasPostagensPageState();
}

class _MinhasPostagensPageState extends State<MinhasPostagensPage> {
  final PostagensService _postagensService = PostagensService();
  late Future<List<Postagem>> _postagens;

  @override
  void initState() {
    super.initState();
    _carregarPostagens();
  }

  void _carregarPostagens() {
    _postagens = _postagensService.getMinhasPostagens();
  }

  Future<void> _abrirFormulario({Postagem? postagem}) async {
    final tituloController = TextEditingController(
      text: postagem?.titulo ?? '',
    );
    final conteudoController = TextEditingController(
      text: postagem?.conteudo ?? '',
    );
    var categoriaSelecionada = postagem == null
        ? 'Projetos'
        : _forumCategories.keys.firstWhere(
            (label) =>
                _forumCategories[label] ==
                postagem.categorias.trim().toLowerCase(),
            orElse: () => 'Projetos',
          );
    final tagsSelecionadas = <String>{...?postagem?.tags};
    String? erroFormulario;

    try {
      final dados = await showDialog<_DadosPostagem>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              postagem == null ? 'Criar postagem' : 'Editar postagem',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: categoriaSelecionada,
                    decoration: const InputDecoration(
                      labelText: 'Categoria',
                      border: OutlineInputBorder(),
                    ),
                    items: _forumCategories.keys
                        .map(
                          (categoria) => DropdownMenuItem(
                            value: categoria,
                            child: Text(categoria),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => categoriaSelecionada = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tituloController,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Título (mínimo 10 caracteres)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: conteudoController,
                    minLines: 4,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Conteúdo',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tags',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    children: _forumTags.map((tag) {
                      return FilterChip(
                        label: Text(tag),
                        selected: tagsSelecionadas.contains(tag),
                        selectedColor: const Color(0xFFD8EAF0),
                        onSelected: (selecionada) {
                          setDialogState(() {
                            if (selecionada) {
                              tagsSelecionadas.add(tag);
                            } else {
                              tagsSelecionadas.remove(tag);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  if (erroFormulario != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        erroFormulario!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF28A2F),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final titulo = tituloController.text.trim();
                  final conteudo = conteudoController.text.trim();
                  if (titulo.length < 10 || conteudo.isEmpty) {
                    setDialogState(
                      () => erroFormulario =
                          'Informe um título com pelo menos 10 caracteres e o conteúdo.',
                    );
                    return;
                  }
                  Navigator.pop(
                    dialogContext,
                    _DadosPostagem(
                      titulo: titulo,
                      categorias: _forumCategories[categoriaSelecionada]!,
                      conteudo: conteudo,
                      tags: tagsSelecionadas.toList(),
                    ),
                  );
                },
                child: Text(postagem == null ? 'Publicar' : 'Salvar'),
              ),
            ],
          ),
        ),
      );

      if (dados == null) return;
      if (postagem == null) {
        await _postagensService.criarPostagem(
          titulo: dados.titulo,
          categorias: dados.categorias,
          conteudo: dados.conteudo,
          tags: dados.tags,
        );
      } else {
        await _postagensService.editarPostagem(
          id: postagem.id,
          autorId: postagem.usuarioId,
          titulo: dados.titulo,
          categorias: dados.categorias,
          conteudo: dados.conteudo,
          tags: dados.tags,
        );
      }

      if (!mounted) return;
      setState(_carregarPostagens);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            postagem == null
                ? 'Postagem criada com sucesso.'
                : 'Postagem atualizada com sucesso.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível salvar a postagem: $e')),
      );
    } finally {
      tituloController.dispose();
      conteudoController.dispose();
    }
  }

  Future<void> _excluir(Postagem postagem) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir postagem?'),
        content: Text('Deseja excluir "${postagem.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF28A2F),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    try {
      await _postagensService.excluirPostagem(
        id: postagem.id,
        autorId: postagem.usuarioId,
      );
      if (!mounted) return;
      setState(_carregarPostagens);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Postagem excluída com sucesso.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível excluir a postagem: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas postagens'),
        centerTitle: true,
        foregroundColor: const Color(0xFF0F3C4E),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: const Color(0xFFF28A2F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Criar post'),
      ),
      body: FutureBuilder<List<Postagem>>(
        future: _postagens,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Não foi possível carregar suas postagens.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => setState(_carregarPostagens),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          final postagens = snapshot.data ?? [];
          if (postagens.isEmpty) {
            return const Center(
              child: Text('Você ainda não publicou no fórum.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: postagens.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final postagem = postagens[index];
              return Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFD8E7EC)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        postagem.categoriaLabel,
                        style: const TextStyle(
                          color: Color(0xFF0A6D8E),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        postagem.titulo,
                        style: const TextStyle(
                          color: Color(0xFFF28A2F),
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(postagem.conteudo),
                      if (postagem.tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: postagem.tags
                              .map(
                                (tag) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE1F0F5),
                                    border: Border.all(
                                      color: const Color(0xFFB8DCE8),
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    tag,
                                    style: const TextStyle(
                                      color: Color(0xFF0A6D8E),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => _abrirFormulario(
                              postagem: postagem,
                            ),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Editar'),
                          ),
                          TextButton.icon(
                            onPressed: () => _excluir(postagem),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Excluir'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DadosPostagem {
  const _DadosPostagem({
    required this.titulo,
    required this.categorias,
    required this.conteudo,
    required this.tags,
  });

  final String titulo;
  final String categorias;
  final String conteudo;
  final List<String> tags;
}
