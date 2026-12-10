import 'package:app_todosporum/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthActionTile extends StatelessWidget {
  const AuthActionTile({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final logado = snapshot.data != null;
        return ListTile(
          leading: Icon(logado ? Icons.logout : Icons.login),
          iconColor: const Color(0xFFF28A2F),
          title: Text(
            logado ? 'Sair' : 'Login/Registre-se',
            style: const TextStyle(color: Color(0xFFF28A2F)),
          ),
          onTap: () => _executarAcao(context, logado),
        );
      },
    );
  }

  Future<void> _executarAcao(BuildContext context, bool logado) async {
    final navigator = Navigator.of(context);
    if (!logado) {
      navigator.pop();
      await navigator.pushNamed('/login');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    try {
      await AuthService().sair();
      if (!context.mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Você saiu da sua conta.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível sair da conta: $error')),
      );
    }
  }
}

class AuthActionButton extends StatelessWidget {
  const AuthActionButton({super.key, this.showLabel = false});

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final logado = snapshot.data != null;
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: ElevatedButton(
            onPressed: () async {
              if (!logado) {
                await Navigator.of(context).pushNamed('/login');
                return;
              }

              try {
                await AuthService().sair();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Você saiu da sua conta.')),
                );
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Não foi possível sair da conta: $error'),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF28A2F),
              foregroundColor: Colors.white,
              shape: showLabel
                  ? RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    )
                  : const CircleBorder(),
              padding: showLabel
                  ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
                  : EdgeInsets.zero,
              minimumSize: showLabel ? null : const Size(45, 45),
              fixedSize: showLabel ? null : const Size(45, 45),
              elevation: 0,
            ),
            child: showLabel
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(logado ? Icons.logout : Icons.login),
                      const SizedBox(width: 6),
                      Text(logado ? 'Sair' : 'Login/Registre-se'),
                    ],
                  )
                : Icon(
                    logado ? Icons.logout : Icons.login,
                    semanticLabel: logado ? 'Sair' : 'Login/Registre-se',
                  ),
          ),
        );
      },
    );
  }
}
