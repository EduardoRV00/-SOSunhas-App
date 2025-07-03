import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sosunhas/core/widgets/loading_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  bool _loading = true;

  final _nameController = TextEditingController();
  final _birthController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _passwordController = TextEditingController(text: '********');
  File? _profileImage;

  String? _docId;
  String? _profileImageUrl; // Se quiser usar URL depois

  // Adicione os outros campos do cadastro conforme o seu modelo
  final _phoneController = TextEditingController();
  final _cpfController = TextEditingController();
  final _addressController = TextEditingController();
  final _keywordController1 = TextEditingController();
  final _keywordController2 = TextEditingController();
  final _contactController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final doc =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        _docId = user.uid;
        _nameController.text = data['name'] ?? '';
        _birthController.text = data['birthDate'] ?? '';
        _emailController.text = user.email ?? '';
        _cityController.text = data['city'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _cpfController.text = data['cpf'] ?? '';
        _addressController.text = data['address'] ?? '';
        _keywordController1.text = data['emergencyKeyword1'] ?? '';
        _keywordController2.text = data['emergencyKeyword2'] ?? '';
        _contactController.text = data['emergencyContact'] ?? '';
        _profileImageUrl = data['profileImageUrl'];
        _loading = false;
      });
    } else {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_docId == null) return;
    showCustomLoadingDialog(context);

    String? newProfileImageUrl = _profileImageUrl;
    if (_profileImage != null) {
      newProfileImageUrl = await _uploadProfileImage(_docId!);
    }

    await FirebaseFirestore.instance.collection('users').doc(_docId).update({
      'name': _nameController.text.trim(),
      'birthDate': _birthController.text.trim(),
      'email': _emailController.text.trim(),
      'city': _cityController.text.trim(),
      'phone': _phoneController.text.trim(),
      'cpf': _cpfController.text.trim(),
      'address': _addressController.text.trim(),
      'emergencyKeyword1': _keywordController1.text.trim(),
      'emergencyKeyword2': _keywordController2.text.trim(),
      'emergencyContact': _contactController.text.trim(),
      'profileImageUrl': newProfileImageUrl,
    });

    closeCustomLoadingDialog(context);

    setState(() {
      _editing = false;
      _loading = false;
      _profileImageUrl = newProfileImageUrl;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dados atualizados com sucesso!')),
    );
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
        // Se for salvar no Firebase Storage, adicione lógica aqui
      });
    }
  }

  // Data picker para data de nascimento
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _birthController.text =
          "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
    }
  }

  Future<String?> _uploadProfileImage(String uid) async {
    if (_profileImage == null) return _profileImageUrl;
    final ref = FirebaseStorage.instance.ref().child('profile_images/$uid.jpg');
    await ref.putFile(_profileImage!);
    return await ref.getDownloadURL();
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Meu Perfil",
          style: TextStyle(
            color: Colors.black87,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      // Foto de perfil
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 54,
                            backgroundColor: Colors.white,
                            backgroundImage:
                                _profileImage != null
                                    ? FileImage(_profileImage!)
                                    : (_profileImageUrl != null
                                            ? NetworkImage(_profileImageUrl!)
                                            : null)
                                        as ImageProvider<Object>?,
                            child:
                                _profileImage == null &&
                                        _profileImageUrl == null
                                    ? Icon(
                                      Icons.person,
                                      size: 54,
                                      color: Colors.black38,
                                    )
                                    : null,
                          ),
                          Positioned(
                            right: 2,
                            bottom: 2,
                            child: InkWell(
                              onTap:
                                  _editing
                                      ? () async {
                                        await _pickImage();
                                      }
                                      : null,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: magenta,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(7),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Nome completo
                      _buildProfileField(
                        label: 'Nome completo',
                        controller: _nameController,
                        enabled: _editing,
                      ),
                      // Data de nascimento
                      _buildProfileField(
                        label: 'Data de nascimento',
                        controller: _birthController,
                        enabled: _editing,
                        readOnly: true,
                        onTap: _editing ? _pickDate : null,
                      ),
                      // Email
                      _buildProfileField(
                        label: 'Endereço de e-mail',
                        controller: _emailController,
                        enabled: false,
                      ),
                      // Cidade
                      _buildProfileField(
                        label: 'Cidade',
                        controller: _cityController,
                        enabled: _editing,
                      ),
                      // Celular
                      _buildProfileField(
                        label: 'Celular',
                        controller: _phoneController,
                        enabled: _editing,
                      ),
                      // CPF
                      _buildProfileField(
                        label: 'CPF',
                        controller: _cpfController,
                        enabled: _editing,
                      ),
                      // Endereço
                      _buildProfileField(
                        label: 'Endereço',
                        controller: _addressController,
                        enabled: _editing,
                      ),
                      // Palavras-chave de emergência
                      _buildProfileField(
                        label: 'Palavra-chave de emergência 1',
                        controller: _keywordController1,
                        enabled: _editing,
                      ),
                      _buildProfileField(
                        label: 'Palavra-chave de emergência 2',
                        controller: _keywordController2,
                        enabled: _editing,
                      ),
                      // Contato de emergência
                      _buildProfileField(
                        label: 'Contato de emergência',
                        controller: _contactController,
                        enabled: _editing,
                      ),
                      // Senha (placeholder, não editável via tela de perfil)
                      _buildProfileField(
                        label: 'Senha',
                        controller: _passwordController,
                        enabled: false,
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      // Botão Editar/Salvar
                      _editing
                          ? SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: _saveProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: magenta,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Salvar',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          )
                          : SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() => _editing = true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: magenta,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Editar',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          ),
                      // Botão Sair
                      TextButton(
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          if (context.mounted) {
                            Navigator.of(
                              context,
                            ).popUntil((route) => route.isFirst);
                          }
                        },
                        child: Text(
                          'Sair',
                          style: TextStyle(
                            color: magenta,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildProfileField({
    required String label,
    required TextEditingController controller,
    bool enabled = true,
    bool obscureText = false,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          TextField(
            controller: controller,
            enabled: enabled,
            obscureText: obscureText,
            readOnly: readOnly,
            onTap: onTap,
            decoration: InputDecoration(
              filled: true,
              fillColor: enabled ? Colors.white : Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(
                vertical: 13,
                horizontal: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
