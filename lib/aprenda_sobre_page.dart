import 'dart:typed_data';

import 'package:app_todosporum/app_bottom_nav.dart';
import 'package:app_todosporum/contatos_page.dart';
import 'package:app_todosporum/forum_page.dart';
import 'package:app_todosporum/home_page.dart';
import 'package:app_todosporum/model/aprenda_post.dart';

import 'package:app_todosporum/services/aprenda_post_service.dart';
import 'package:app_todosporum/sobre_nos_page.dart';
import 'package:app_todosporum/widgets/auth_action.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

// ============================================================
// PÁGINA "APRENDA SOBRE"
// ============================================================
// Esta página funciona como uma área de educação/informação do app.
// No momento ela está mais simples, mas a estrutura segue o padrão do
// restante do app: uma tela com Scaffold + navegação inferior.
//
// O importante aqui é entender que cada tela do app é independente,
// mas todas compartilham a mesma navegação principal por meio da barra
// de baixo. Isso permite navegar entre Home, Fórum, Aprender e Perfil.
// ============================================================
class AprendaSobrePage extends StatefulWidget {
  const AprendaSobrePage({super.key});

  @override
  State<AprendaSobrePage> createState() => _AprendaSobrePageState();
}

class _AprendaSobrePageState extends State<AprendaSobrePage> {
  final ImagePicker _picker = ImagePicker();
  final AprendaPostService _aprendaPostService = AprendaPostService();
  late Future<List<AprendaSobre>> _aprendaSobre;
  bool _mostrarVideos = false;
  bool _ehAdmin = false;
  bool _verificandoAdmin = true;

  @override
  void initState() {
    super.initState();
    _carregarAprendaSobre();
    _verificarAdmin();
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

  void _carregarAprendaSobre() {
    _aprendaSobre = _aprendaPostService.getAprendaSobre();
  }

  Future<void> _verificarAdmin() async {
    try {
      final ehAdmin = await _aprendaPostService.usuarioAtualEhAdmin();
      if (!mounted) return;
      setState(() {
        _ehAdmin = ehAdmin;
        _verificandoAdmin = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _verificandoAdmin = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Não foi possível verificar as permissões administrativas: $e',
          ),
        ),
      );
    }
  }

  Future<void> _abrirFormulario({AprendaSobre? conteudo}) async {
    if (!_ehAdmin) return;

    final autorController = TextEditingController(text: conteudo?.autor ?? '');
    final tituloController = TextEditingController(
      text: conteudo?.titulo ?? '',
    );
    final resumoController = TextEditingController(
      text: conteudo?.resumo ?? '',
    );
    final conteudoController = TextEditingController(
      text: conteudo?.conteudo ?? '',
    );
    final videoController = TextEditingController(
      text: conteudo?.videos ?? '',
    );
    Uint8List? imagemBytesSelecionada;
    String? nomeImagemSelecionada;
    Uint8List? videoBytesSelecionados;
    String? nomeVideoSelecionado;
    var tipoSelecionado = conteudo?.isVideo == true ? 'Vídeo' : 'Artigo';
    String? erroFormulario;

    try {
      final dados = await showDialog<_DadosAprenda>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> selecionarImagem(ImageSource origem) async {
              try {
                final imagem = await _picker.pickImage(
                  source: origem,
                  imageQuality: 80,
                );
                if (imagem == null || !dialogContext.mounted) return;
                final bytes = await imagem.readAsBytes();
                if (!dialogContext.mounted) return;

                setDialogState(() {
                  erroFormulario = null;
                  imagemBytesSelecionada = bytes;
                  nomeImagemSelecionada = imagem.name;
                });
              } catch (erro) {
                if (!dialogContext.mounted) return;
                setDialogState(
                  () => erroFormulario =
                      'Não foi possível selecionar a imagem: $erro',
                );
              }
            }

            Future<void> selecionarVideo(ImageSource origem) async {
              try {
                final video = await _picker.pickVideo(source: origem);
                if (video == null || !dialogContext.mounted) return;
                final bytes = await video.readAsBytes();
                if (!dialogContext.mounted) return;

                setDialogState(() {
                  erroFormulario = null;
                  videoBytesSelecionados = bytes;
                  nomeVideoSelecionado = video.name;
                });
              } catch (erro) {
                if (!dialogContext.mounted) return;
                setDialogState(
                  () => erroFormulario =
                      'Não foi possível selecionar o vídeo: $erro',
                );
              }
            }

            return AlertDialog(
              title: Text(
                conteudo == null ? 'Novo conteúdo' : 'Editar conteúdo',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: tipoSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de conteúdo',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Artigo',
                          child: Text('Artigo'),
                        ),
                        DropdownMenuItem(value: 'Vídeo', child: Text('Vídeo')),
                      ],
                      onChanged: (valor) {
                        if (valor != null) {
                          setDialogState(() {
                            tipoSelecionado = valor;
                            if (valor != 'Vídeo') {
                              videoBytesSelecionados = null;
                              nomeVideoSelecionado = null;
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: autorController,
                      decoration: const InputDecoration(
                        labelText: 'Autor',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: tituloController,
                      decoration: const InputDecoration(
                        labelText: 'Título',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: resumoController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Resumo',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: conteudoController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Conteúdo',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD7D7D7),
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: imagemBytesSelecionada != null
                          ? Image.memory(
                              imagemBytesSelecionada!,
                              fit: BoxFit.cover,
                            )
                          : (conteudo?.imagem != null)
                          ? Image.network(
                              _aprendaPostService.getImagemUrl(
                                conteudo!.imagem!,
                              ),
                              fit: BoxFit.cover,
                              webHtmlElementStrategy:
                                  WebHtmlElementStrategy.fallback,
                              errorBuilder: (_, _, _) => const Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : const Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 48,
                                color: Colors.grey,
                              ),
                            ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                selecionarImagem(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Câmera'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                selecionarImagem(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Galeria'),
                          ),
                        ),
                      ],
                    ),
                    if (nomeImagemSelecionada != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Imagem selecionada: $nomeImagemSelecionada',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (conteudo?.imagem != null &&
                        imagemBytesSelecionada == null)
                      const Text(
                        'A imagem atual será mantida se nenhuma nova for selecionada.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12),
                      ),
                    if (tipoSelecionado == 'Vídeo') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: videoController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Link do vídeo (opcional com anexo)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (nomeVideoSelecionado != null)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Vídeo selecionado: $nomeVideoSelecionado',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  selecionarVideo(ImageSource.camera),
                              icon: const Icon(Icons.videocam),
                              label: const Text('Câmera'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  selecionarVideo(ImageSource.gallery),
                              icon: const Icon(Icons.video_library),
                              label: const Text('Galeria'),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (erroFormulario != null) ...[
                      const SizedBox(height: 10),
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
                    final camposObrigatorios = [
                      autorController.text,
                      tituloController.text,
                      resumoController.text,
                      conteudoController.text,
                    ];
                    if (camposObrigatorios.any(
                          (campo) => campo.trim().isEmpty,
                        ) ||
                        (tipoSelecionado == 'Vídeo' &&
                            videoController.text.trim().isEmpty &&
                            videoBytesSelecionados == null)) {
                      setDialogState(
                        () => erroFormulario =
                            'Preencha todos os campos obrigatórios.',
                      );
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      _DadosAprenda(
                        autor: autorController.text.trim(),
                        titulo: tituloController.text.trim(),
                        resumo: resumoController.text.trim(),
                        conteudo: conteudoController.text.trim(),
                        tipo: tipoSelecionado,
                        videoUrl:
                            tipoSelecionado == 'Vídeo' &&
                                videoBytesSelecionados == null
                            ? videoController.text.trim()
                            : null,
                        imagemBytes: imagemBytesSelecionada,
                        imagemNome: nomeImagemSelecionada,
                        videoBytes: tipoSelecionado == 'Vídeo'
                            ? videoBytesSelecionados
                            : null,
                        videoNome: tipoSelecionado == 'Vídeo'
                            ? nomeVideoSelecionado
                            : null,
                      ),
                    );
                  },
                  child: Text(conteudo == null ? 'Criar' : 'Salvar'),
                ),
              ],
            );
          },
        ),
      );

      if (dados == null) return;
      if (conteudo == null) {
        await _aprendaPostService.criarAprendaSobre(
          autor: dados.autor,
          titulo: dados.titulo,
          resumo: dados.resumo,
          conteudo: dados.conteudo,
          tipo: dados.tipo,
          videoUrl: dados.videoUrl,
          imagemBytes: dados.imagemBytes,
          imagemNome: dados.imagemNome,
          videoBytes: dados.videoBytes,
          videoNome: dados.videoNome,
        );
      } else {
        await _aprendaPostService.editarAprendaSobre(
          id: conteudo.id,
          autor: dados.autor,
          titulo: dados.titulo,
          resumo: dados.resumo,
          conteudo: dados.conteudo,
          tipo: dados.tipo,
          videoUrl: dados.videoUrl,
          imagemBytes: dados.imagemBytes,
          imagemNome: dados.imagemNome,
          videoBytes: dados.videoBytes,
          videoNome: dados.videoNome,
        );
      }

      if (!mounted) return;
      setState(_carregarAprendaSobre);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            conteudo == null
                ? 'Conteúdo criado com sucesso.'
                : 'Conteúdo atualizado com sucesso.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível salvar o conteúdo: $e')),
      );
    } finally {
      autorController.dispose();
      tituloController.dispose();
      resumoController.dispose();
      conteudoController.dispose();
      videoController.dispose();
    }
  }

  Future<void> _excluirConteudo(AprendaSobre conteudo) async {
    if (!_ehAdmin) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir conteúdo?'),
        content: Text('Deseja excluir "${conteudo.titulo}"?'),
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
      await _aprendaPostService.excluirAprendaSobre(conteudo.id);
      if (!mounted) return;
      setState(_carregarAprendaSobre);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conteúdo excluído com sucesso.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível excluir o conteúdo: $e')),
      );
    }
  }

  Future<void> _mostrarOpcoes(AprendaSobre conteudo) async {
    if (!_ehAdmin || _verificandoAdmin) return;

    final acao = await showModalBottomSheet<_AcaoAprenda>(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.edit_outlined,
                color: Color(0xFF0A6D8E),
              ),
              title: const Text('Editar'),
              onTap: () => Navigator.pop(context, _AcaoAprenda.editar),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: Color(0xFFF28A2F),
              ),
              title: const Text('Excluir'),
              onTap: () => Navigator.pop(context, _AcaoAprenda.excluir),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;
    if (acao == _AcaoAprenda.editar) {
      await _abrirFormulario(conteudo: conteudo);
    } else if (acao == _AcaoAprenda.excluir) {
      await _excluirConteudo(conteudo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // BLOCO 2.1: Cabeçalho da página
      appBar: AppBar(
        title: const Text("Aprenda Sobre"),
        centerTitle: true,
        actions: [
          if (_ehAdmin && !_verificandoAdmin)
            IconButton(
              tooltip: 'Adicionar conteúdo',
              onPressed: () => _abrirFormulario(),
              icon: const Icon(Icons.add_circle_outline),
              color: const Color(0xFFF28A2F),
            ),
        ],
      ),

      // BLOCO 2.2: Menu lateral (drawer) e navegação entre telas
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // BLOCO 2.2.1: Cabeçalho do menu
            DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF0F3C4E)),
              child: Text(
                "Todos Por Um",
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
            ),
            const AuthActionTile(),

            // BLOCO 2.2.2: Item inicial do menu
            ListTile(
              leading: Icon(Icons.home),
              iconColor: Color(0xFFF28A2F),
              title: Text("Inicio", style: TextStyle(color: Color(0xFFF28A2F))),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => HomeScreen()),
                );
              },
            ),

            // BLOCO 2.2.3: Navegação para a tela de Fórum
            ListTile(
              leading: Icon(Icons.forum),
              iconColor: Color(0xFFF28A2F),
              title: Text("Fórum", style: TextStyle(color: Color(0xFFF28A2F))),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ForumPage()),
                );
              },
            ),

            // BLOCO 2.2.4: Navegação para a própria página "Sobre Nós"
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

            // BLOCO 2.2.5: Navegação para a tela "Aprenda sobre"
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

            // BLOCO 2.2.6: Navegação para a tela de Contatos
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

            // BLOCO 2.2.7: Navegação para a tela de Políticas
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

      body: FutureBuilder<List<AprendaSobre>>(
        future: _aprendaSobre,
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (asyncSnapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Não foi possível carregar os conteúdos.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(_carregarAprendaSobre);
                      },
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final conteudos = asyncSnapshot.data ?? [];
          final conteudosFiltrados = conteudos
              .where((conteudo) => conteudo.isVideo == _mostrarVideos)
              .toList();

          return Column(
            children: [
              if (_ehAdmin && !_verificandoAdmin)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Mantenha um conteúdo pressionado para editar ou excluir.',
                    style: TextStyle(
                      color: Color(0xFF0F3C4E),
                      fontSize: 12,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Artigos'),
                      icon: Icon(Icons.article_outlined),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Vídeos'),
                      icon: Icon(Icons.play_circle_outline),
                    ),
                  ],
                  selected: {_mostrarVideos},
                  onSelectionChanged: (selection) {
                    setState(() => _mostrarVideos = selection.first);
                  },
                ),
              ),
              Expanded(
                child: conteudosFiltrados.isEmpty
                    ? Center(
                        child: Text(
                          _mostrarVideos
                              ? 'Nenhum vídeo encontrado.'
                              : 'Nenhum artigo encontrado.',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: conteudosFiltrados.length,
                        itemBuilder: (context, index) {
                          final aprendaPost = conteudosFiltrados[index];
                          final imagem = aprendaPost.imagem?.trim();
                          final imagemUrl = imagem == null || imagem.isEmpty
                              ? null
                              : _aprendaPostService.getImagemUrl(imagem);

                          return InkWell(
                            onTap: () => _abrirConteudo(aprendaPost),
                            onLongPress: _ehAdmin && !_verificandoAdmin
                                ? () => _mostrarOpcoes(aprendaPost)
                                : null,
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              color: Colors.white,
                              elevation: 0,
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(
                                  color: Color(0xFFCDB2D9),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: double.infinity,
                                    height: 160,
                                    color: const Color(0xFFE4E9EF),
                                    child: imagemUrl != null
                                        ? Image.network(
                                            imagemUrl,
                                            fit: BoxFit.cover,
                                            webHtmlElementStrategy:
                                                WebHtmlElementStrategy.fallback,
                                            errorBuilder:
                                                (context, erro, stack) =>
                                                    _iconeConteudo(aprendaPost),
                                          )
                                        : _iconeConteudo(aprendaPost),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEFF4F8),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                aprendaPost.tipo,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 15),
                                            Text(
                                              aprendaPost.dataFormatada,
                                              style: const TextStyle(
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          aprendaPost.titulo,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            color: Color(0xFF1B2A4A),
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          aprendaPost.resumo,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF5B6B79),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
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
          );
        },
      ),

      // BLOCO 2.3: Barra inferior visível em todas as telas
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }
          if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ForumPage()),
            );
          }
          if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AprendaSobrePage()),
            );
          }
          if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const UserAreaPage()),
            );
          }
        },
      ),
    );
  }

  Widget _iconeConteudo(AprendaSobre conteudo) {
    return Center(
      child: Icon(
        conteudo.isVideo ? Icons.play_circle_outline : Icons.article_outlined,
        size: 56,
        color: const Color(0xFF0F3C4E),
      ),
    );
  }

  void _abrirConteudo(AprendaSobre conteudo) {
    if (conteudo.isVideo) {
      final video = conteudo.videos?.trim();
      if (video == null || video.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Este vídeo não possui um link válido.'),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _VideoAprendaPage(
            titulo: conteudo.titulo,
            url: _aprendaPostService.getMediaUrl(video),
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(conteudo.titulo),
        content: SingleChildScrollView(
          child: Text(conteudo.conteudo),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}

enum _AcaoAprenda { editar, excluir }

class _DadosAprenda {
  const _DadosAprenda({
    required this.autor,
    required this.titulo,
    required this.resumo,
    required this.conteudo,
    required this.tipo,
    this.videoUrl,
    this.imagemBytes,
    this.imagemNome,
    this.videoBytes,
    this.videoNome,
  });

  final String autor;
  final String titulo;
  final String resumo;
  final String conteudo;
  final String tipo;
  final String? videoUrl;
  final Uint8List? imagemBytes;
  final String? imagemNome;
  final Uint8List? videoBytes;
  final String? videoNome;
}

class _VideoAprendaPage extends StatefulWidget {
  const _VideoAprendaPage({required this.titulo, required this.url});

  final String titulo;
  final String url;

  @override
  State<_VideoAprendaPage> createState() => _VideoAprendaPageState();
}

class _VideoAprendaPageState extends State<_VideoAprendaPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: WebViewWidget(controller: _controller),
    );
  }
}
