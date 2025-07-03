import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:sosunhas/app_remote_config_service.dart';

import '../../../core/di/injection.dart';
import '../data/user_profile_model.dart';
import '../../auth/data/auth_repository.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  final _cpfController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _keywordController1 = TextEditingController();
  final _keywordController2 = TextEditingController();
  final _contactController = TextEditingController();

  File? _profileImage;
  bool _hasCompleted = false;

  // Upload da foto e retorna URL
  Future<String?> _uploadProfileImage(String uid) async {
    if (_profileImage == null) return null;
    final ref = FirebaseStorage.instance.ref().child('profile_images/$uid.jpg');
    await ref.putFile(_profileImage!);
    return await ref.getDownloadURL();
  }

  // Função para disparar para o n8n
  Future<void> _sendToN8N(UserProfile profile) async {
    final n8nUrlInfo = AppRemoteConfigService.n8nUrlInfo;
    try {
      final response = await http.post(
        Uri.parse(n8nUrlInfo),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'uid': profile.uid,
          'name': profile.name,
          'email': profile.email,
          'emergencyKeyword1': profile.emergencyKeyword1,
          'emergencyKeyword2': profile.emergencyKeyword2,
          'emergencyContact': profile.emergencyContact,
        }),
      );
      // print('Webhook status: ${response.statusCode}');
    } catch (e) {
      // print('Erro webhook: $e');
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _cpfController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _keywordController1.dispose();
    _keywordController2.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F0F0),
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) async {
            if (state is AuthAuthenticated && !_hasCompleted) {
              _hasCompleted = true;
              final user = state.user;

              // Upload da imagem (se tiver)
              String? profileUrl;
              if (_profileImage != null) {
                profileUrl = await _uploadProfileImage(user.uid);
              }

              // Cria perfil
              final profile = UserProfile(
                uid: user.uid,
                name: _nameController.text.trim(),
                email: _emailController.text.trim(),
                phone: _phoneController.text.trim(),
                birthDate: _dobController.text.trim(),
                cpf: _cpfController.text.trim(),
                city: _cityController.text.trim(),
                address: _addressController.text.trim(),
                emergencyKeyword1: _keywordController1.text.trim(),
                emergencyKeyword2: _keywordController2.text.trim(),
                emergencyContact: _contactController.text.trim(),
                profileImageUrl: profileUrl,
              );

              await getIt<AuthRepository>().saveUserProfile(profile);
              await _sendToN8N(profile);

              context.go('/home');
            } else if (state is AuthUnauthenticated && state.message != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message!)));
            }
          },
          builder: (context, state) {
            return SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const SizedBox(height: 28),
                          const Text(
                            "Crie sua conta",
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 54,
                                backgroundColor: Colors.white,
                                backgroundImage:
                                    _profileImage != null
                                        ? FileImage(_profileImage!)
                                        : null,
                                child:
                                    _profileImage == null
                                        ? const Icon(
                                          Icons.person,
                                          color: Colors.grey,
                                          size: 56,
                                        )
                                        : null,
                              ),
                              Positioned(
                                bottom: 5,
                                right: 5,
                                child: GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFD8006C),
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(7),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Cadastro",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // E-mail
                          _textField(
                            controller: _emailController,
                            icon: Icons.email_outlined,
                            label: 'E-mail',
                            inputType: TextInputType.emailAddress,
                          ),
                          // Nome
                          _textField(
                            controller: _nameController,
                            icon: Icons.person_outline,
                            label: 'Nome Completo',
                          ),
                          // Celular
                          _textField(
                            controller: _phoneController,
                            icon: Icons.phone,
                            label: 'Celular',
                            inputType: TextInputType.phone,
                          ),
                          // Data de nascimento
                          _textField(
                            controller: _dobController,
                            icon: Icons.calendar_today,
                            label: 'Data de nascimento (DD/MM/AAAA)',
                            inputType: TextInputType.datetime,
                          ),
                          // CPF
                          _textField(
                            controller: _cpfController,
                            icon: Icons.badge,
                            label: 'CPF',
                            inputType: TextInputType.number,
                          ),
                          // Cidade
                          _textField(
                            controller: _cityController,
                            icon: Icons.location_city,
                            label: 'Cidade/Região administrativa',
                          ),
                          // Endereço
                          _textField(
                            controller: _addressController,
                            icon: Icons.home,
                            label: 'Endereço',
                          ),
                          // Palavra-chave de emergência 1
                          _textField(
                            controller: _keywordController1,
                            icon: Icons.lock_outline,
                            label: 'Palavra-chave de emergência 1',
                          ),
                          // Palavra-chave de emergência 2
                          _textField(
                            controller: _keywordController2,
                            icon: Icons.lock_outline,
                            label: 'Palavra-chave de emergência 2',
                          ),
                          // Contato de emergência
                          _textField(
                            controller: _contactController,
                            icon: Icons.contact_phone,
                            label: 'Contato de emergência',
                          ),
                          // Senha
                          _textField(
                            controller: _passwordController,
                            icon: Icons.lock,
                            label: 'Senha',
                            obscure: true,
                          ),
                          // Confirmar senha
                          _textField(
                            controller: _confirmPasswordController,
                            icon: Icons.lock,
                            label: 'Confirme a senha',
                            obscure: true,
                          ),
                          const SizedBox(height: 18),
                          state is AuthLoading
                              ? const CircularProgressIndicator()
                              : SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFD8006C),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(32),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                  ),
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      final cubit = context.read<AuthCubit>();
                                      final email =
                                          _emailController.text.trim();
                                      final password =
                                          _passwordController.text.trim();
                                      final confirm =
                                          _confirmPasswordController.text
                                              .trim();
                                      if (password != confirm) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Senhas não conferem!',
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      cubit.signUp(email, password);
                                    }
                                  },
                                  child: const Text(
                                    'Cadastrar',
                                    style: TextStyle(fontSize: 17),
                                  ),
                                ),
                              ),
                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: const Text.rich(
                              TextSpan(
                                text: 'Já possui cadastro? ',
                                children: [
                                  TextSpan(
                                    text: 'Entre por aqui',
                                    style: TextStyle(
                                      color: Color(0xFFD8006C),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    TextInputType? inputType,
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.5),
      child: TextFormField(
        controller: controller,
        keyboardType: inputType,
        obscureText: obscure,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.pink[300]),
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Campo obrigatório';
          }
          return null;
        },
      ),
    );
  }
}
