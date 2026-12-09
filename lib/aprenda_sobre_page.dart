import 'package:app_todosporum/app_bottom_nav.dart';
import 'package:app_todosporum/contatos_page.dart';
import 'package:app_todosporum/forum_page.dart';
import 'package:app_todosporum/home_page.dart';
import 'package:app_todosporum/model/aprenda_post.dart';
import 'package:app_todosporum/politicas_page.dart';
import 'package:app_todosporum/services/aprenda_post_service.dart';
import 'package:app_todosporum/sobre_nos_page.dart';
import 'package:flutter/material.dart';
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
  final AprendaPostService _aprendaPostService = AprendaPostService();
  late Future<List<AprendaSobre>> _aprendaSobre;
  bool _mostrarVideos = false;

  @override
  void initState() {
    super.initState();
    _carregarAprendaSobre();
  }

  Future<void> _carregarAprendaSobre() async {
    _aprendaSobre = _aprendaPostService.getAprendaSobre();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // BLOCO 2.1: Cabeçalho da página
      appBar: AppBar(title: Text("Aprenda Sobre"), centerTitle: true),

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
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PoliticasPage()),
                );
              },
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
                                            errorBuilder: (context, erro, stack) =>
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
        selectedIndex: 0,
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
          const SnackBar(content: Text('Este vídeo não possui um link válido.')),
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
