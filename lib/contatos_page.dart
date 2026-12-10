import 'package:app_todosporum/app_bottom_nav.dart';
import 'package:app_todosporum/aprenda_sobre_page.dart';
import 'package:app_todosporum/forum_page.dart';
import 'package:app_todosporum/home_page.dart';
import 'package:app_todosporum/sobre_nos_page.dart';
import 'package:app_todosporum/widgets/auth_action.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContatosPage extends StatefulWidget {
  const ContatosPage({super.key});

  @override
  State<ContatosPage> createState() => _ContatosPageState();
}

class _ContatosPageState extends State<ContatosPage> {
  // Identidade visual Todos Por Um
  static const Color azulPrincipal = Color(0xFF05668D);
  static const Color azulSecundario = Color(0xFF0A6D8E);
  static const Color azulMenu = Color(0xFF0F3C4E);
  static const Color laranja = Color(0xFFF28A2F);
  static const Color fundo = Color(0xFFEAF3F5);

  // Abre a página de políticas de privacidade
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
          const SnackBar(
            content: Text('Não foi possível abrir o site.'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível abrir o site: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,

      // Barra superior
      appBar: AppBar(
        title: const Text(
          'Contato',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: azulPrincipal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      // Menu lateral
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: azulMenu,
              ),
              child: const Text(
                'Todos Por Um',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                ),
              ),
            ),

            const AuthActionTile(),

            // Início
            ListTile(
              leading: const Icon(Icons.home),
              iconColor: laranja,
              title: const Text(
                'Inicio',
                style: TextStyle(color: laranja),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HomeScreen(),
                  ),
                );
              },
            ),

            // Fórum
            ListTile(
              leading: const Icon(Icons.forum),
              iconColor: laranja,
              title: const Text(
                'Fórum',
                style: TextStyle(color: laranja),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ForumPage(),
                  ),
                );
              },
            ),

            // Sobre Nós
            ListTile(
              leading: const Icon(Icons.assignment_late_outlined),
              iconColor: laranja,
              title: const Text(
                'Sobre Nós',
                style: TextStyle(color: laranja),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SobreNosPage(),
                  ),
                );
              },
            ),

            // Aprenda sobre
            ListTile(
              leading: const Icon(Icons.menu_book),
              iconColor: laranja,
              title: const Text(
                'Aprenda sobre',
                style: TextStyle(color: laranja),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AprendaSobrePage(),
                  ),
                );
              },
            ),

            // Contatos
            ListTile(
              leading: const Icon(Icons.call),
              iconColor: laranja,
              title: const Text(
                'Contatos',
                style: TextStyle(color: laranja),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ContatosPage(),
                  ),
                );
              },
            ),

            // Políticas
            ListTile(
              leading: const Icon(Icons.announcement_outlined),
              iconColor: laranja,
              title: const Text(
                'Nossas Políticas',
                style: TextStyle(color: laranja),
              ),
              onTap: _abrirSite,
            ),
          ],
        ),
      ),

      // Conteúdo da página
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 450,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      azulPrincipal,
                      azulSecundario,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: azulPrincipal.withValues(alpha: 0.20),
                      blurRadius: 15,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Ícone de atendimento
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Título
                    const Text(
                      'Fale com a equipe Todos Por Um!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Texto introdutório
                    const Text(
                      'Você também pode entrar em contato '
                      'com nossa equipe por meio de uma '
                      'de nossas redes de comunicação:',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Telefone
                    _ContatoItem(
                      icon: Icons.phone_in_talk_rounded,
                      titulo: 'Telefone',
                      informacao: '(14) 0000-0000',
                    ),

                    const SizedBox(height: 16),

                    // E-mail
                    _ContatoItem(
                      icon: Icons.mail_outline_rounded,
                      titulo: 'E-mail',
                      informacao: 'todosporum@gmail.com',
                    ),

                    const SizedBox(height: 32),

                    // Divisor
                    Divider(
                      color: Colors.white.withValues(alpha: 0.65),
                      thickness: 1,
                    ),

                    const SizedBox(height: 20),

                    // Redes sociais
                    const Text(
                      'Nossas redes sociais:',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Ícones das redes sociais
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 22,
                      runSpacing: 16,
                      children: [
                        _RedeSocial(
                          icone: Icons.smart_display_rounded,
                          nome: 'YouTube',
                        ),
                        _RedeSocial(
                          texto: '𝕏',
                          nome: 'X',
                        ),
                        _RedeSocial(
                          icone: Icons.chat_rounded,
                          nome: 'WhatsApp',
                        ),
                        _RedeSocial(
                          texto: 'f',
                          nome: 'Facebook',
                        ),
                        _RedeSocial(
                          icone: Icons.camera_alt_rounded,
                          nome: 'Instagram',
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),

      // Barra de navegação inferior
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: 0,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const HomeScreen(),
              ),
            );
          }

          if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ForumPage(),
              ),
            );
          }

          if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const AprendaSobrePage(),
              ),
            );
          }

          if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const UserAreaPage(),
              ),
            );
          }
        },
      ),
    );
  }
}

// ============================================================
// COMPONENTE DOS CARDS DE CONTATO
// ============================================================

class _ContatoItem extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String informacao;

  const _ContatoItem({
    required this.icon,
    required this.titulo,
    required this.informacao,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  informacao,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// COMPONENTE DOS ÍCONES DAS REDES SOCIAIS
// ============================================================

class _RedeSocial extends StatelessWidget {
  final IconData? icone;
  final String? texto;
  final String nome;

  const _RedeSocial({
    this.icone,
    this.texto,
    required this.nome,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: nome,
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: icone != null
            ? Icon(
                icone,
                color: const Color(0xFF05668D),
                size: 25,
              )
            : Text(
                texto!,
                style: const TextStyle(
                  color: Color(0xFF05668D),
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
