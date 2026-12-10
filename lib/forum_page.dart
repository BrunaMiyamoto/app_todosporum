import 'package:app_todosporum/app_bottom_nav.dart';
import 'package:app_todosporum/aprenda_sobre_page.dart';
import 'package:app_todosporum/contatos_page.dart';
import 'package:app_todosporum/home_page.dart';
import 'package:app_todosporum/model/postagem.dart';

import 'package:app_todosporum/services/auth_service.dart';
import 'package:app_todosporum/services/postagens_service.dart';
import 'package:app_todosporum/sobre_nos_page.dart';
import 'package:app_todosporum/widgets/auth_action.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  static const Map<String, String> _categoryValues = {
    'Projetos': 'projetos',
    'Reclamações': 'reclamacao',
    'Dúvidas': 'duvida',
  };
  static const List<String> _allTags = [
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

  final List<String> _categories = _categoryValues.keys.toList();
  final PostagensService _postagensService = PostagensService();
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Postagem>> _postagens;
  String _selectedCategory = 'Projetos';
  String? _selectedTag;
  bool _ehAdmin = false;

  @override
  void initState() {
    super.initState();
    _carregarPostagens();
    _verificarPerfil();
  }

  Future<void> _abrirSite() async {
    final uri = Uri.parse(
      'https://todosporum.infinityfreeapp.com/politicaprivacidade',
    );
    try {
      final aberto = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!aberto && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível abrir o site.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível abrir o site: $error')),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _carregarPostagens() {
    _postagens = _postagensService.getPostagens();
  }

  Future<void> _verificarPerfil() async {
    try {
      final sessao = await _authService.obterSessaoAtual();
      final usuario = await _authService.obterPerfilAtual(sessao);
      if (!mounted) return;
      setState(() {
        _ehAdmin =
            usuario['perfil']?.toString().trim().toLowerCase() == 'admin';
      });
    } on AuthApiException catch (error) {
      if (!mounted || error.statusCode == 401 || error.statusCode == 404) {
        return;
      }
      _mostrarErro('Não foi possível verificar o perfil: ${error.message}');
    } catch (error) {
      if (!mounted) return;
      _mostrarErro('Não foi possível verificar o perfil: $error');
    }
  }

  List<Postagem> _filtrarPostagens(List<Postagem> postagens) {
    final consulta = _searchController.text.trim().toLowerCase();
    return postagens.where((postagem) {
      final categoriaCorresponde = postagem.categoriaLabel == _selectedCategory;
      final tagCorresponde =
          _selectedTag == null || postagem.hasTag(_selectedTag!);
      final texto = [
        postagem.titulo,
        postagem.conteudo,
        postagem.categoriaLabel,
        postagem.autor ?? '',
        ...postagem.tags,
      ].join(' ').toLowerCase();
      final buscaCorresponde = consulta.isEmpty || texto.contains(consulta);

      return categoriaCorresponde && tagCorresponde && buscaCorresponde;
    }).toList();
  }

  List<String> _tagsDisponiveis(List<Postagem> postagens) {
    final tagsDaApi = <String, String>{};
    for (final tag in postagens.expand((postagem) => postagem.tags)) {
      final rotulo = _rotuloTag(tag);
      if (rotulo != null) {
        tagsDaApi.putIfAbsent(_normalizarTag(rotulo), () => rotulo);
      }
    }

    final tags = tagsDaApi.values.toList()..sort();
    return tags.isEmpty ? _allTags : tags;
  }

  String? _rotuloTag(String tag) {
    final normalizada = _normalizarTag(tag);
    final categorias = {
      ..._categoryValues.keys.map(_normalizarTag),
      ..._categoryValues.values.map(_normalizarTag),
    };
    if (normalizada.isEmpty || categorias.contains(normalizada)) return null;

    for (final tagConhecida in _allTags) {
      if (_normalizarTag(tagConhecida) == normalizada) return tagConhecida;
    }
    return tag.trim();
  }

  String _normalizarTag(String tag) => tag
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[áàâãä]'), 'a')
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[íìîï]'), 'i')
      .replaceAll(RegExp('[óòôõö]'), 'o')
      .replaceAll(RegExp('[úùûü]'), 'u')
      .replaceAll('ç', 'c');

  Future<void> _abrirFormulario({Postagem? postagem}) async {
    if (postagem == null) {
      try {
        await _authService.obterSessaoAtual();
      } on AuthApiException catch (error) {
        if (!mounted) return;
        if (error.statusCode == 401 || error.statusCode == 404) {
          Navigator.pushNamed(context, '/login');
        } else {
          _mostrarErro(error.message);
        }
        return;
      }
    }
    if (!mounted) return;

    final tituloController = TextEditingController(
      text: postagem?.titulo ?? '',
    );
    final conteudoController = TextEditingController(
      text: postagem?.conteudo ?? '',
    );
    var categoriaSelecionada = postagem?.categoriaLabel ?? _selectedCategory;
    final tagsSelecionadas = <String>{...?postagem?.tags};
    String? erroFormulario;

    try {
      final dados = await showDialog<_DadosForum>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(postagem == null ? 'Criar post' : 'Editar post'),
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
                    items: _categories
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
                    children: _allTags.map((tag) {
                      return FilterChip(
                        label: Text(tag),
                        selected: tagsSelecionadas.contains(tag),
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
                  backgroundColor: const Color(0xFF5E9A43),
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
                    _DadosForum(
                      titulo: titulo,
                      conteudo: conteudo,
                      categoria: _categoryValues[categoriaSelecionada]!,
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
          categorias: dados.categoria,
          conteudo: dados.conteudo,
          tags: dados.tags,
        );
      } else {
        await _postagensService.editarPostagem(
          id: postagem.id,
          autorId: postagem.usuarioId,
          titulo: dados.titulo,
          categorias: dados.categoria,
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
                ? 'Postagem publicada com sucesso.'
                : 'Postagem atualizada com sucesso.',
          ),
        ),
      );
    } on AuthApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401 || error.statusCode == 404) {
        Navigator.pushNamed(context, '/login');
      } else {
        _mostrarErro(error.message);
      }
    } catch (error) {
      if (!mounted) return;
      _mostrarErro('Não foi possível salvar a postagem: $error');
    } finally {
      tituloController.dispose();
      conteudoController.dispose();
    }
  }

  Future<void> _mostrarOpcoesAdmin(Postagem postagem) async {
    if (!_ehAdmin) return;

    final acao = await showModalBottomSheet<_AcaoPostagem>(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar postagem'),
              onTap: () => Navigator.pop(context, _AcaoPostagem.editar),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: Color(0xFFF28A2F),
              ),
              title: const Text('Excluir postagem'),
              onTap: () => Navigator.pop(context, _AcaoPostagem.excluir),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (acao == _AcaoPostagem.editar) {
      await _abrirFormulario(postagem: postagem);
    } else if (acao == _AcaoPostagem.excluir) {
      await _excluirPostagem(postagem);
    }
  }

  Future<void> _excluirPostagem(Postagem postagem) async {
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
    } catch (error) {
      if (!mounted) return;
      _mostrarErro('Não foi possível excluir a postagem: $error');
    }
  }

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fórum'), centerTitle: true),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF0F3C4E)),
              child: Text(
                "Todos Por Um",
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
            ),
            const AuthActionTile(),
            ListTile(
              leading: Icon(Icons.home),
              iconColor: Color(0xFFF28A2F),
              title: Text(
                "Inicio",
                style: TextStyle(color: Color(0xFFF28A2F)),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => HomeScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.forum),
              iconColor: Color(0xFFF28A2F),
              title: Text(
                "Fórum",
                style: TextStyle(color: Color(0xFFF28A2F)),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ForumPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.assignment_late_outlined),
              iconColor: Color(0xFFF28A2F),
              title: Text(
                "Sobre Nós",
                style: TextStyle(color: Color(0xFFF28A2F)),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SobreNosPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.menu_book),
              iconColor: Color(0xFFF28A2F),
              title: Text(
                "Aprenda sobre",
                style: TextStyle(color: Color(0xFFF28A2F)),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AprendaSobrePage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.call),
              iconColor: Color(0xFFF28A2F),
              title: Text(
                "Contatos",
                style: TextStyle(color: Color(0xFFF28A2F)),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ContatosPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.announcement_outlined),
              iconColor: Color(0xFFF28A2F),
              title: Text(
                "Nossas Políticas",
                style: TextStyle(color: Color(0xFFF28A2F)),
              ),
              onTap: _abrirSite,
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: 1,
        onTap: (index) {
          final page = switch (index) {
            0 => const HomeScreen(),
            1 => const ForumPage(),
            2 => const AprendaSobrePage(),
            _ => const UserAreaPage(),
          };
          Navigator.pushReplacement(
            context,
            MaterialPageRoute<void>(builder: (_) => page),
          );
        },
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
                  const Text('Não foi possível carregar as postagens.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => setState(_carregarPostagens),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          final todasPostagens = snapshot.data ?? [];
          final postagens = _filtrarPostagens(todasPostagens);
          final tags = _tagsDisponiveis(todasPostagens);

          return SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: const Color(0xFFEAF3F5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: _ForumCategoryRow(
                    categories: _categories,
                    selectedCategory: _selectedCategory,
                    onSelect: (category) {
                      setState(() => _selectedCategory = category);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    height: 54,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                hintText: 'Pesquisar por uma publicação...',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF6A7F8B),
                                  fontSize: 15,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                border: const OutlineInputBorder(
                                  borderRadius: BorderRadius.horizontal(
                                    left: Radius.circular(12),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFF0A6D8E),
                                  ),
                                ),
                                enabledBorder: const OutlineInputBorder(
                                  borderRadius: BorderRadius.horizontal(
                                    left: Radius.circular(12),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFF0A6D8E),
                                  ),
                                ),
                                focusedBorder: const OutlineInputBorder(
                                  borderRadius: BorderRadius.horizontal(
                                    left: Radius.circular(12),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFF0A6D8E),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 54,
                            height: 54,
                            child: Material(
                              color: const Color(0xFF5E9A43),
                              child: IconButton(
                                onPressed: () {
                                  FocusScope.of(context).unfocus();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.search),
                                color: Colors.white,
                                iconSize: 28,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  height: 52,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: ElevatedButton(
                    onPressed: () => _abrirFormulario(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5E9A43),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      '+ Criar Post',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 60,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: tags.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final tag = index == 0 ? 'Todos' : tags[index - 1];
                      final selecionada =
                          (index == 0 && _selectedTag == null) ||
                          _selectedTag == tag;
                      return GestureDetector(
                        onTap: () {
                          setState(
                            () => _selectedTag = index == 0 ? null : tag,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          constraints: const BoxConstraints(minWidth: 100),
                          decoration: BoxDecoration(
                            color: selecionada
                                ? const Color(0xFF0A6D8E)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selecionada
                                  ? const Color(0xFF0A6D8E)
                                  : const Color(0xFFD8E7EC),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: selecionada
                                  ? Colors.white
                                  : const Color(0xFF0F2C3A),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: postagens.isEmpty
                      ? const Center(
                          child: Text(
                            'Nenhuma postagem encontrada nesta categoria.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          itemCount: postagens.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final postagem = postagens[index];
                            return GestureDetector(
                              onLongPress: _ehAdmin
                                  ? () => _mostrarOpcoesAdmin(postagem)
                                  : null,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFFE3EEF2),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Spacer(),
                                        Flexible(
                                          child: Text(
                                            'Por: ${postagem.autor ?? 'Usuário ${postagem.usuarioId}'}',
                                            textAlign: TextAlign.end,
                                            style: const TextStyle(
                                              color: Color(0xFF1F3A46),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (postagem.tags.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: postagem.tags
                                            .map(
                                              (tag) => Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFE1F0F5,
                                                  ),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFFB8DCE8,
                                                    ),
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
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
                                    const SizedBox(height: 12),
                                    Text(
                                      postagem.titulo,
                                      style: const TextStyle(
                                        color: Color(0xFFF28A2F),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      postagem.conteudo,
                                      style: const TextStyle(
                                        color: Color(0xFF1F3A46),
                                        fontSize: 15,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Widget page,
  }) {
    return ListTile(
      leading: Icon(icon),
      iconColor: const Color(0xFFF28A2F),
      title: Text(label, style: const TextStyle(color: Color(0xFFF28A2F))),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => page),
        );
      },
    );
  }
}

class _ForumCategoryRow extends StatelessWidget {
  const _ForumCategoryRow({
    required this.categories,
    required this.selectedCategory,
    required this.onSelect,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF5F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E7EC)),
      ),
      child: Row(
        children: categories.map((category) {
          final selected = category == selectedCategory;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(category),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: selected
                        ? const Color(0xFF0F3C4E)
                        : const Color(0xFF4E6D7B),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

enum _AcaoPostagem { editar, excluir }

class _DadosForum {
  const _DadosForum({
    required this.titulo,
    required this.conteudo,
    required this.categoria,
    required this.tags,
  });

  final String titulo;
  final String conteudo;
  final String categoria;
  final List<String> tags;
}
