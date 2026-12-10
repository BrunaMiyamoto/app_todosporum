import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_todosporum/services/auth_service.dart';
import 'package:app_todosporum/widgets/auth_action.dart';

// ============================================================
// BARRA DE NAVEGAÇÃO INFERIOR (BOTTOM NAVIGATION)
// ============================================================
// Este widget é usado em várias telas para criar a navegação inferior,
// como Home, Fórum, Aprender e Perfil.
//
// Ele funciona como um componente reutilizável: em vez de repetir a
// mesma estrutura em cada página, você cria uma vez e passa a aba
// selecionada e a função que será chamada ao clicar em um item.
//
// Regras importantes:
// - selectedIndex controla qual item está ativo
// - onTap recebe a posição do item clicado
// - os itens são acessados por índice: [0, 1, 2, 3]
//
// Se quiser duplicar esse padrão em outra tela, basta reaproveitar o
// mesmo widget e ajustar as rotas de cada item.
// ============================================================
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF0A6D8E),
          unselectedItemColor: const Color(0xFF7A8B96),
          elevation: 0,
          selectedFontSize: 0,
          unselectedFontSize: 0,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.forum), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// BLOCO 2: ÁREA DO USUÁRIO / PERFIL
// ============================================================
// Esta tela representa a área de perfil do usuário. Ela é exibida na
// última aba do menu inferior e serve como espaço de identidade do app.
//
// Os dados são carregados pela API autenticada; usuários administradores
// também recebem acesso à gestão dos conteúdos de Aprenda Sobre.
// ============================================================
class UserAreaPage extends StatefulWidget {
  const UserAreaPage({super.key});

  @override
  State<UserAreaPage> createState() => _UserAreaPageState();
}

class _UserAreaPageState extends State<UserAreaPage> {
  final AuthService _authService = AuthService();
  late Future<Map<String, dynamic>> _perfil;

  @override
  void initState() {
    super.initState();
    _carregarPerfil();
  }

  void _carregarPerfil() {
    _perfil = _buscarPerfil();
  }

  Future<Map<String, dynamic>> _buscarPerfil() async {
    final sessao = await _authService.obterSessaoAtual();
    return _authService.obterPerfilAtual(sessao);
  }

  Future<void> _sair() async {
    try {
      await _authService.sair();
      if (!mounted) return;
      setState(_carregarPerfil);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Você saiu da sua conta.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível sair da conta: $error')),
      );
    }
  }

  Future<void> _abrirSite() async {
    final uri = Uri.parse('https://todosporum.infinityfreeapp.com/');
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF3F5),
      appBar: AppBar(
        title: const Text('Meu perfil'),
        centerTitle: true,
        foregroundColor: const Color(0xFF0F3C4E),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _perfil,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            final precisaLogin =
                error is AuthApiException &&
                (error.statusCode == 401 || error.statusCode == 404);
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      precisaLogin ? Icons.person_outline : Icons.cloud_off,
                      size: 58,
                      color: const Color(0xFF0A6D8E),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      precisaLogin
                          ? 'Entre ou crie uma conta para ver seu perfil.'
                          : 'Não foi possível carregar seus dados.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    if (precisaLogin)
                      const AuthActionButton(showLabel: true)
                    else
                      OutlinedButton(
                        onPressed: () => setState(_carregarPerfil),
                        child: const Text('Tentar novamente'),
                      ),
                  ],
                ),
              ),
            );
          }

          final usuario = snapshot.data ?? {};
          final nome =
              usuario['nome_social']?.toString().trim().isNotEmpty == true
              ? usuario['nome_social'].toString()
              : usuario['nome']?.toString() ?? 'Usuário';
          final ehAdmin =
              usuario['perfil']?.toString().trim().toLowerCase() == 'admin';
          final dadosPerfil = <(String, String)>[
            ('Nome', usuario['nome']?.toString() ?? ''),
            ('Nome social', usuario['nome_social']?.toString() ?? ''),
            ('E-mail', usuario['email']?.toString() ?? ''),
            ('Contato', usuario['contato']?.toString() ?? ''),
            ('Data de nascimento', usuario['dt_nasc']?.toString() ?? ''),
            ('CEP', usuario['cep']?.toString() ?? ''),
            ('Rua', usuario['rua']?.toString() ?? ''),
            ('Número', usuario['numero']?.toString() ?? ''),
            ('Bairro', usuario['bairro']?.toString() ?? ''),
            ('Cidade', usuario['cidade']?.toString() ?? ''),
          ];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0A6D8E), Color(0xFF1FA2C7)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 34,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: Color(0xFF0A6D8E),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nome,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ehAdmin ? 'Administrador' : 'Usuário',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFD8E7EC)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: dadosPerfil
                        .where((dado) => dado.$2.trim().isNotEmpty)
                        .map(
                          (dado) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              dado.$1,
                              style: const TextStyle(
                                color: Color(0xFF6A7F8B),
                                fontSize: 12,
                              ),
                            ),
                            subtitle: Text(
                              dado.$2,
                              style: const TextStyle(
                                color: Color(0xFF0F2C3A),
                                fontSize: 15,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ProfileAction(
                icon: Icons.forum_outlined,
                label: 'Minhas postagens',
                onTap: () => Navigator.pushNamed(context, '/minhas-postagens'),
              ),
              const SizedBox(height: 10),
              _ProfileAction(
                icon: Icons.open_in_new,
                label: 'Editar dados pessoais no site',
                onTap: _abrirSite,
              ),
              const SizedBox(height: 10),
              _ProfileAction(
                icon: Icons.logout,
                label: 'Sair da conta',
                onTap: _sair,
              ),
              if (ehAdmin) ...[
                const SizedBox(height: 10),
                _ProfileAction(
                  icon: Icons.menu_book_outlined,
                  label: 'Gerenciar Aprenda Sobre',
                  onTap: () => Navigator.pushNamed(context, '/aprenda'),
                ),
              ],
            ],
          );
        },
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: 3,
        onTap: (index) {
          final rota = switch (index) {
            0 => '/',
            1 => '/forum',
            2 => '/aprenda',
            _ => '/perfil',
          };
          Navigator.pushNamedAndRemoveUntil(context, rota, (route) => false);
        },
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD8E7EC)),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFF28A2F)),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF0A6D8E)),
        onTap: onTap,
      ),
    );
  }
}
