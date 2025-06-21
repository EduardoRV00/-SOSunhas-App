import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _emailController = TextEditingController();
  bool _emailSent = false;
  bool _loading = false;

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      setState(() {
        _emailSent = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar email de redefinição')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color magenta = const Color(0xFFD8006C);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F0F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ilustração (opcional, mesmo estilo das outras telas)
              // Imagem no topo (SVG/PNG de unhas)
              Container(
                margin: const EdgeInsets.only(bottom: 28, top: 10),
                child: Image.asset(
                  'assets/images/homepage.png', // Altere para seu asset real
                  height: 200,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 22),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Redefinir senha",
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Informe seu e-mail para receber um link de redefinição.",
                  style: TextStyle(color: Colors.black54, fontSize: 15),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                enabled: !_emailSent,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.alternate_email, color: magenta),
                  hintText: 'E-mail',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              _emailSent
                  ? Column(
                    children: [
                      Icon(Icons.check_circle, color: magenta, size: 40),
                      const SizedBox(height: 10),
                      Text(
                        'Verifique seu e-mail para redefinir sua senha!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: magenta,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Voltar para login'),
                      ),
                    ],
                  )
                  : SizedBox(
                    width: double.infinity,
                    height: 48,
                    child:
                        _loading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                              onPressed: _resetPassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: magenta,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                                elevation: 0,
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              child: const Text('Enviar link de redefinição'),
                            ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
