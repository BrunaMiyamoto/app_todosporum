import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'services/auth_service.dart';

const _authBlue = Color(0xFF0A6D8E);
const _authOrange = Color(0xFFF28A2F);
const _authBackground = Color(0xFFEAF3F5);

final _firebaseAuth = FirebaseAuth.instance;

Future<void>? _googleInitialization;

void _returnHome(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

// ============================================================
// AUTENTICAÇÃO COM GOOGLE
// ============================================================

Future<UserCredential> _signInWithGoogle() async {
  if (kIsWeb) {
    final provider = GoogleAuthProvider();

    return _firebaseAuth.signInWithPopup(provider);
  }

  _googleInitialization ??= GoogleSignIn.instance.initialize();

  await _googleInitialization;

  final googleAccount = await GoogleSignIn.instance.authenticate();

  final googleAuthentication = googleAccount.authentication;

  final idToken = googleAuthentication.idToken;

  if (idToken == null) {
    throw Exception('Não foi possível obter o token da conta Google.');
  }

  final credential = GoogleAuthProvider.credential(idToken: idToken);

  return _firebaseAuth.signInWithCredential(credential);
}

// ============================================================
// ENCAMINHAMENTO APÓS AUTENTICAÇÃO FIREBASE
// ============================================================

Future<void> _encaminharAposFirebase(
  BuildContext context,
  UserCredential credential,
) async {
  final usuarioFirebase = credential.user;

  if (usuarioFirebase == null) {
    _showMessage(
      context,
      'Não foi possível identificar o usuário autenticado.',
    );
    return;
  }

  try {
    final idToken = await usuarioFirebase.getIdToken();

    if (idToken == null) {
      throw Exception('Não foi possível obter o token de autenticação.');
    }

    final resposta = await AuthService().loginComFirebase(idToken);

    if (resposta['token'] is! String || resposta['usuario'] is! Map) {
      throw const FormatException(
        'A API não retornou os dados da sessão do usuário.',
      );
    }

    if (!context.mounted) return;

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil('/perfil', (route) => false);
  } on AuthApiException catch (e) {
    if (!context.mounted) return;

    if (e.statusCode == 404) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => EmailSignupFormPage(existingUser: usuarioFirebase),
        ),
      );
      return;
    }

    _showMessage(context, e.message);
  } catch (e) {
    if (!context.mounted) return;

    _showMessage(context, e.toString().replaceFirst('Exception: ', ''));
  }
}

// ============================================================
// TELA INICIAL DE LOGIN
// ============================================================

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Future<void> _loginGoogle(BuildContext context) async {
    try {
      final credential = await _signInWithGoogle();

      if (!context.mounted) return;

      await _encaminharAposFirebase(context, credential);
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;

      _showMessage(context, _firebaseErrorMessage(e));
    } catch (e) {
      if (!context.mounted) return;

      _showMessage(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _loginTelefone(BuildContext context) async {
    final credential = await Navigator.push<UserCredential>(
      context,
      MaterialPageRoute<UserCredential>(builder: (_) => const PhoneAuthPage()),
    );

    if (credential == null || !context.mounted) return;

    await _encaminharAposFirebase(context, credential);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _authBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => _returnHome(context),
                      icon: const Icon(Icons.home_outlined),
                      label: const Text('Voltar para início'),
                    ),
                  ),
                  const _AuthLogo(),
                  const SizedBox(height: 22),
                  const Text(
                    'Bem-vindo(a)!',
                    style: TextStyle(
                      color: _authBlue,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Entre na sua conta Todos Por Um',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  _AuthCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Como deseja entrar?',
                          style: TextStyle(
                            color: _authBlue,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _AuthMethodButton(
                          icon: Icons.email_outlined,
                          label: 'Continuar com e-mail',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const EmailLoginPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _AuthMethodButton(
                          icon: Icons.g_mobiledata,
                          label: 'Continuar com Google',
                          onPressed: () => _loginGoogle(context),
                        ),
                        const SizedBox(height: 12),
                        _AuthMethodButton(
                          icon: Icons.phone_android_outlined,
                          label: 'Continuar com telefone',
                          onPressed: () => _loginTelefone(context),
                        ),
                        const SizedBox(height: 22),
                        const Divider(),
                        const SizedBox(height: 12),
                        const Text(
                          'Ainda não tem uma conta?',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const SignupPage(),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _authBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          child: const Text('CRIAR MINHA CONTA'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// LOGIN COM E-MAIL E SENHA
// ============================================================

class EmailLoginPage extends StatefulWidget {
  const EmailLoginPage({super.key});

  @override
  State<EmailLoginPage> createState() => _EmailLoginPageState();
}

class _EmailLoginPageState extends State<EmailLoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      await _encaminharAposFirebase(context, credential);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      _showMessage(context, _firebaseErrorMessage(e));
    } catch (e) {
      if (!mounted) return;

      _showMessage(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _authBackground,
      appBar: AppBar(
        title: const Text('Entrar com e-mail'),
        centerTitle: true,
        backgroundColor: _authBackground,
        foregroundColor: _authBlue,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: _AuthCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Acesse sua conta',
                        style: TextStyle(
                          color: _authBlue,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _AuthField(
                        label: 'E-mail',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 16),
                      _AuthField(
                        label: 'Senha',
                        controller: _passwordController,
                        obscureText: _hidePassword,
                        validator: _requiredValidator('Informe sua senha.'),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _hidePassword = !_hidePassword;
                            });
                          },
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            _showMessage(
                              context,
                              'A recuperação de senha será implementada em uma próxima etapa.',
                            );
                          },
                          child: const Text('Esqueceu sua senha?'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _loading ? null : _login,
                        style: FilledButton.styleFrom(
                          backgroundColor: _authBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('ENTRAR'),
                      ),
                      const SizedBox(height: 18),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const SignupPage(),
                            ),
                          );
                        },
                        child: const Text('Ainda não tem conta? Cadastre-se'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// TELA INICIAL DE CADASTRO
// ============================================================

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  Future<void> _cadastroGoogle(BuildContext context) async {
    try {
      final credential = await _signInWithGoogle();

      if (!context.mounted) return;

      await _encaminharAposFirebase(context, credential);
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;

      _showMessage(context, _firebaseErrorMessage(e));
    } catch (e) {
      if (!context.mounted) return;

      _showMessage(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _cadastroTelefone(BuildContext context) async {
    final credential = await Navigator.push<UserCredential>(
      context,
      MaterialPageRoute<UserCredential>(builder: (_) => const PhoneAuthPage()),
    );

    if (credential == null || !context.mounted) return;

    await _encaminharAposFirebase(context, credential);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _authBackground,
      appBar: AppBar(
        title: const Text('Criar conta'),
        centerTitle: true,
        backgroundColor: _authBackground,
        foregroundColor: _authBlue,
        actions: [
          TextButton.icon(
            onPressed: () => _returnHome(context),
            icon: const Icon(Icons.home_outlined),
            label: const Text('Início'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  const _AuthLogo(),
                  const SizedBox(height: 22),
                  const Text(
                    'Faça parte do Todos Por Um',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _authBlue,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Escolha como deseja criar sua conta.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 26),
                  _AuthCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _AuthMethodButton(
                          icon: Icons.email_outlined,
                          label: 'Cadastrar com e-mail e senha',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const EmailSignupFormPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _AuthMethodButton(
                          icon: Icons.g_mobiledata,
                          label: 'Cadastrar com Google',
                          onPressed: () => _cadastroGoogle(context),
                        ),
                        const SizedBox(height: 12),
                        _AuthMethodButton(
                          icon: Icons.phone_android_outlined,
                          label: 'Cadastrar com telefone',
                          onPressed: () => _cadastroTelefone(context),
                        ),
                        const SizedBox(height: 22),
                        const Divider(),
                        const SizedBox(height: 12),
                        const Text(
                          'Já tem uma conta?',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const LoginPage(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _authBlue,
                            side: const BorderSide(color: _authBlue),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          child: const Text('FAZER LOGIN'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// FORMULÁRIO DE DADOS COMPLEMENTARES
// ============================================================

class EmailSignupFormPage extends StatefulWidget {
  const EmailSignupFormPage({super.key, this.existingUser});

  final User? existingUser;

  @override
  State<EmailSignupFormPage> createState() => _EmailSignupFormPageState();
}

class _EmailSignupFormPageState extends State<EmailSignupFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _nomeSocialController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _dataNascimentoController = TextEditingController();
  final _cpfController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _shareData = false;
  bool _acceptTerms = false;
  bool _hidePassword = true;
  bool _hideConfirmation = true;
  bool _loading = false;

  bool get _isFirebaseUser => widget.existingUser != null;

  @override
  void initState() {
    super.initState();

    _emailController.text = widget.existingUser?.email ?? '';

    _telefoneController.text = widget.existingUser?.phoneNumber ?? '';
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _nomeSocialController.dispose();
    _emailController.dispose();
    _telefoneController.dispose();
    _dataNascimentoController.dispose();
    _cpfController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptTerms) {
      _showMessage(context, 'Aceite os Termos de Serviço para continuar.');
      return;
    }

    final dataNascimento = _converterData(
      _dataNascimentoController.text.trim(),
    );

    if (dataNascimento == null) {
      _showMessage(context, 'Informe uma data válida no formato DD/MM/AAAA.');
      return;
    }

    final telefone = _normalizarTelefone(_telefoneController.text);

    if (telefone == null) {
      _showMessage(context, 'Informe um telefone válido com DDD.');
      return;
    }

    setState(() => _loading = true);

    try {
      User? usuarioFirebase = widget.existingUser;

      // Para cadastro por e-mail, cria a conta no Firebase.
      if (usuarioFirebase == null) {
        final resultado = await _firebaseAuth.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        usuarioFirebase = resultado.user;
      }

      if (usuarioFirebase == null) {
        throw Exception('Não foi possível criar a conta no Firebase.');
      }

      final idToken = await usuarioFirebase.getIdToken(true);

      if (idToken == null) {
        throw Exception('Não foi possível obter o token de autenticação.');
      }

      final dados = <String, dynamic>{
        'nome': _nomeController.text.trim(),
        'nome_social': _nomeSocialController.text.trim().isEmpty
            ? null
            : _nomeSocialController.text.trim(),
        'email': _emailController.text.trim(),
        'contato': telefone,
        'dt_nasc': dataNascimento,
        'cpf': _cpfController.text.replaceAll(RegExp(r'\D'), ''),
        'compartilhar_dados': _shareData,
        'aceite_termos': true,
      };

      final resposta = await AuthService().registrarComFirebase(
        idToken: idToken,
        dados: dados,
      );

      if (!mounted) return;
      if (resposta['token'] is! String || resposta['usuario'] is! Map) {
        throw const FormatException(
          'A API não retornou os dados da sessão do usuário.',
        );
      }

      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/perfil', (route) => false);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      _showMessage(context, _firebaseErrorMessage(e));
    } on AuthApiException catch (e) {
      if (!mounted) return;

      _showMessage(context, e.message);
    } catch (e) {
      if (!mounted) return;

      _showMessage(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _clearForm() {
    _formKey.currentState!.reset();

    _nomeController.clear();
    _nomeSocialController.clear();

    if (widget.existingUser?.email == null) {
      _emailController.clear();
    }

    if (widget.existingUser?.phoneNumber == null) {
      _telefoneController.clear();
    }

    _dataNascimentoController.clear();
    _cpfController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();

    setState(() {
      _shareData = false;
      _acceptTerms = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _authBackground,
      appBar: AppBar(
        title: const Text('Completar cadastro'),
        centerTitle: true,
        backgroundColor: _authBackground,
        foregroundColor: _authBlue,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Faça seu cadastro',
                      style: TextStyle(
                        color: _authOrange,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Preencha seus dados para criar sua conta. Os campos marcados com * são obrigatórios.',
                    ),
                    const SizedBox(height: 22),
                    const _SectionHeading('Dados pessoais'),
                    const SizedBox(height: 12),
                    _AuthField(
                      label: 'Nome completo *',
                      controller: _nomeController,
                      validator: _requiredValidator(
                        'Informe seu nome completo.',
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 14),
                    _AuthField(
                      label: 'Nome social',
                      controller: _nomeSocialController,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 14),
                    _AuthField(
                      label: 'E-mail *',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                      readOnly: widget.existingUser?.email != null,
                    ),
                    const SizedBox(height: 14),
                    _AuthField(
                      label: 'Número de telefone *',
                      controller: _telefoneController,
                      keyboardType: TextInputType.phone,
                      validator: _requiredValidator('Informe seu telefone.'),
                      readOnly: widget.existingUser?.phoneNumber != null,
                    ),
                    const SizedBox(height: 14),
                    _AuthField(
                      label: 'Data de nascimento *',
                      controller: _dataNascimentoController,
                      hintText: 'DD/MM/AAAA',
                      keyboardType: TextInputType.datetime,
                      validator: _requiredValidator(
                        'Informe sua data de nascimento.',
                      ),
                    ),
                    const SizedBox(height: 14),
                    _AuthField(
                      label: 'CPF *',
                      controller: _cpfController,
                      keyboardType: TextInputType.number,
                      validator: _requiredValidator('Informe seu CPF.'),
                    ),

                    if (!_isFirebaseUser) ...[
                      const SizedBox(height: 22),
                      const _SectionHeading('Crie sua senha'),
                      const SizedBox(height: 12),
                      _AuthField(
                        label: 'Senha *',
                        controller: _passwordController,
                        obscureText: _hidePassword,
                        validator: (value) => value == null || value.length < 6
                            ? 'A senha deve ter pelo menos 6 caracteres.'
                            : null,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _hidePassword = !_hidePassword;
                            });
                          },
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _AuthField(
                        label: 'Confirme sua senha *',
                        controller: _confirmPasswordController,
                        obscureText: _hideConfirmation,
                        validator: (value) => value != _passwordController.text
                            ? 'As senhas não conferem.'
                            : null,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _hideConfirmation = !_hideConfirmation;
                            });
                          },
                          icon: Icon(
                            _hideConfirmation
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _shareData,
                      activeColor: _authBlue,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'Concordo em compartilhar meus dados com a equipe Todos Por Um.',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _shareData = value ?? false;
                        });
                      },
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _acceptTerms,
                      activeColor: _authBlue,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'Li e concordo com os Termos de Serviço da comunidade.',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _acceptTerms = value ?? false;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton(
                          onPressed: _clearForm,
                          child: const Text('Limpar'),
                        ),
                        FilledButton(
                          onPressed: _loading ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: _authBlue,
                            foregroundColor: Colors.white,
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('CRIAR MINHA CONTA'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// AUTENTICAÇÃO POR TELEFONE E SMS
// ============================================================

class PhoneAuthPage extends StatefulWidget {
  const PhoneAuthPage({super.key});

  @override
  State<PhoneAuthPage> createState() => _PhoneAuthPageState();
}

class _PhoneAuthPageState extends State<PhoneAuthPage> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  ConfirmationResult? _confirmationResult;
  String? _verificationId;

  bool _codeSent = false;
  bool _loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final telefone = _normalizarTelefone(_phoneController.text);

    if (telefone == null) {
      _showMessage(context, 'Informe um telefone válido com DDD.');
      return;
    }

    setState(() => _loading = true);

    try {
      if (kIsWeb) {
        // Na Web, o Firebase utiliza reCAPTCHA.
        _confirmationResult = await _firebaseAuth.signInWithPhoneNumber(
          telefone,
        );

        if (!mounted) return;

        setState(() {
          _codeSent = true;
          _loading = false;
        });
      } else {
        // Android e demais plataformas nativas.
        await _firebaseAuth.verifyPhoneNumber(
          phoneNumber: telefone,
          verificationCompleted: (credential) async {
            try {
              final resultado = await _firebaseAuth.signInWithCredential(
                credential,
              );

              if (!mounted) return;

              Navigator.pop(context, resultado);
            } on FirebaseAuthException catch (e) {
              if (!mounted) return;

              _showMessage(context, _firebaseErrorMessage(e));
            }
          },
          verificationFailed: (e) {
            if (!mounted) return;

            setState(() => _loading = false);

            _showMessage(context, _firebaseErrorMessage(e));
          },
          codeSent: (verificationId, resendToken) {
            if (!mounted) return;

            setState(() {
              _verificationId = verificationId;
              _codeSent = true;
              _loading = false;
            });
          },
          codeAutoRetrievalTimeout: (verificationId) {
            _verificationId = verificationId;
          },
          timeout: const Duration(seconds: 60),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      _showMessage(context, _firebaseErrorMessage(e));
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      _showMessage(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _confirmCode() async {
    if (_codeController.text.trim().length < 6) {
      _showMessage(
        context,
        'Informe o código de seis dígitos recebido por SMS.',
      );
      return;
    }

    setState(() => _loading = true);

    try {
      UserCredential resultado;

      if (kIsWeb) {
        final confirmation = _confirmationResult;

        if (confirmation == null) {
          throw Exception('Solicite um novo código de verificação.');
        }

        resultado = await confirmation.confirm(_codeController.text.trim());
      } else {
        final verificationId = _verificationId;

        if (verificationId == null) {
          throw Exception('Solicite um novo código de verificação.');
        }

        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: _codeController.text.trim(),
        );

        resultado = await _firebaseAuth.signInWithCredential(credential);
      }

      if (!mounted) return;

      Navigator.pop(context, resultado);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      _showMessage(context, _firebaseErrorMessage(e));
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      _showMessage(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _authBackground,
      appBar: AppBar(
        title: const Text('Acesso por telefone'),
        centerTitle: true,
        backgroundColor: _authBackground,
        foregroundColor: _authBlue,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: _AuthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.phone_android_outlined,
                      color: _authBlue,
                      size: 48,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Confirme seu telefone',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _authBlue,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _codeSent
                          ? 'Informe o código de seis dígitos enviado para seu telefone.'
                          : 'Informe seu número com DDD para receber um código de verificação.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    _AuthField(
                      label: 'Telefone com DDD',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: _requiredValidator('Informe seu telefone.'),
                    ),
                    if (_codeSent) ...[
                      const SizedBox(height: 16),
                      _AuthField(
                        label: 'Código SMS',
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _loading
                          ? null
                          : _codeSent
                          ? _confirmCode
                          : _sendCode,
                      style: FilledButton.styleFrom(
                        backgroundColor: _authBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _codeSent
                                  ? 'CONFIRMAR CÓDIGO'
                                  : 'ENVIAR CÓDIGO SMS',
                            ),
                    ),
                    if (_codeSent) ...[
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _loading ? null : _sendCode,
                        child: const Text('Enviar código novamente'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// COMPONENTES VISUAIS
// ============================================================

class _AuthLogo extends StatelessWidget {
  const _AuthLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      padding: const EdgeInsets.all(7),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Image.asset('assets/img/logoIcone.jpg', fit: BoxFit.cover),
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(padding: const EdgeInsets.all(22), child: child),
    );
  }
}

class _AuthMethodButton extends StatelessWidget {
  const _AuthMethodButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: _authBlue,
        backgroundColor: _authBackground.withValues(alpha: 0.35),
        side: BorderSide(color: _authBlue.withValues(alpha: 0.25)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 27),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 15),
        ],
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.label,
    this.controller,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.hintText,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? hintText;
  final TextCapitalization textCapitalization;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textCapitalization: textCapitalization,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        filled: true,
        fillColor: _authBackground,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _authBlue, width: 1.5),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: _authOrange,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// ============================================================
// VALIDAÇÕES E CONVERSÕES
// ============================================================

FormFieldValidator<String> _requiredValidator(String message) {
  return (value) => value == null || value.trim().isEmpty ? message : null;
}

String? _validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Informe seu e-mail.';
  }

  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
    return 'Informe um e-mail válido.';
  }

  return null;
}

String? _converterData(String data) {
  final partes = data.split('/');

  if (partes.length != 3) return null;

  final dia = int.tryParse(partes[0]);
  final mes = int.tryParse(partes[1]);
  final ano = int.tryParse(partes[2]);

  if (dia == null || mes == null || ano == null) {
    return null;
  }

  if (ano < 1900 || mes < 1 || mes > 12) {
    return null;
  }

  final dataConvertida = DateTime(ano, mes, dia);

  if (dataConvertida.year != ano ||
      dataConvertida.month != mes ||
      dataConvertida.day != dia) {
    return null;
  }

  return '${ano.toString().padLeft(4, '0')}-'
      '${mes.toString().padLeft(2, '0')}-'
      '${dia.toString().padLeft(2, '0')}';
}

String? _normalizarTelefone(String telefone) {
  String numeros = telefone.replaceAll(RegExp(r'\D'), '');

  if (telefone.trim().startsWith('+')) {
    numeros = '+$numeros';
  } else if (numeros.length == 10 || numeros.length == 11) {
    numeros = '+55$numeros';
  } else if (numeros.length == 12 || numeros.length == 13) {
    numeros = '+$numeros';
  } else {
    return null;
  }

  if (!RegExp(r'^\+[1-9]\d{10,12}$').hasMatch(numeros)) {
    return null;
  }

  return numeros;
}

String _firebaseErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'user-not-found':
    case 'invalid-credential':
    case 'wrong-password':
      return 'E-mail ou senha inválidos.';

    case 'email-already-in-use':
      return 'Este e-mail já está cadastrado. Tente fazer login.';

    case 'invalid-email':
      return 'O e-mail informado é inválido.';

    case 'weak-password':
      return 'A senha precisa ter pelo menos 6 caracteres.';

    case 'too-many-requests':
      return 'Muitas tentativas. Tente novamente mais tarde.';

    case 'invalid-verification-code':
      return 'O código informado está incorreto.';

    case 'session-expired':
      return 'O código expirou. Solicite um novo código.';

    case 'account-exists-with-different-credential':
      return 'Já existe uma conta com este e-mail utilizando outro método de acesso. Entre pelo método original.';

    case 'popup-closed-by-user':
      return 'A janela de autenticação foi fechada.';

    case 'cancelled':
      return 'A autenticação foi cancelada.';

    case 'invalid-phone-number':
      return 'O número de telefone informado é inválido.';

    case 'quota-exceeded':
      return 'O limite de envio de SMS foi atingido. Tente novamente mais tarde.';

    default:
      return e.message ?? 'Não foi possível realizar a autenticação.';
  }
}
