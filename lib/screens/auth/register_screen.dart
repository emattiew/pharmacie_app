import 'package:flutter/material.dart';
import 'package:pharmacie_app/services/auth_service.dart';
import 'package:pharmacie_app/models/user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _loading = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  bool _isValidEmail(String email) {
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(email);
  }

  void _validateInputs() {
    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;

      if (_nameController.text.trim().isEmpty) {
        _nameError = "Le nom est obligatoire";
      }

      if (_emailController.text.trim().isEmpty) {
        _emailError = "L'adresse e-mail est obligatoire";
      } else if (!_isValidEmail(_emailController.text.trim())) {
        _emailError = "Adresse e-mail invalide";
      }

      if (_passwordController.text.trim().isEmpty) {
        _passwordError = "Le mot de passe est obligatoire";
      } else if (_passwordController.text.length < 6) {
        _passwordError = "Minimum 6 caractères";
      }

      if (_confirmController.text.trim().isEmpty) {
        _confirmError = "Confirmez le mot de passe";
      } else if (_passwordController.text !=
          _confirmController.text) {
        _confirmError = "Les mots de passe ne correspondent pas";
      }
    });
  }

  void _showErrorPopup(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Erreur d'inscription"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF90CF8E);
    const secondaryGreen = Color(0xFFA7DCA5);
    const lightFill = Color(0xFFE4FDE1);
    const backgroundLight = Color(0xFFEFFDEE);

    return Scaffold(
      backgroundColor: backgroundLight,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryGreen, secondaryGreen],
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 80),
              const Icon(Icons.person_add,
                  size: 55, color: Colors.white),
              const SizedBox(height: 10),
              const Text(
                "Créer un compte",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(30),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        _buildField(
                          controller: _nameController,
                          hint: "Nom complet",
                          icon: Icons.person_outline,
                          error: _nameError,
                        ),
                        _buildField(
                          controller: _emailController,
                          hint: "Adresse e-mail",
                          icon: Icons.email_outlined,
                          error: _emailError,
                        ),
                        _buildPasswordField(
                          controller: _passwordController,
                          hint: "Mot de passe",
                          obscure: _obscurePassword,
                          toggle: () => setState(() =>
                              _obscurePassword =
                                  !_obscurePassword),
                          error: _passwordError,
                        ),
                        _buildPasswordField(
                          controller: _confirmController,
                          hint: "Confirmer le mot de passe",
                          obscure: _obscureConfirm,
                          toggle: () => setState(() =>
                              _obscureConfirm =
                                  !_obscureConfirm),
                          error: _confirmError,
                        ),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _loading
                                ? null
                                : () async {
                                    _validateInputs();
                                    if (_nameError != null ||
                                        _emailError != null ||
                                        _passwordError !=
                                            null ||
                                        _confirmError !=
                                            null) {
                                      return;
                                    }

                                    setState(() =>
                                        _loading = true);
                                    try {
                                      await AuthService
                                          .register(
                                        _emailController.text
                                            .trim(),
                                        _passwordController.text
                                            .trim(),
                                        _nameController.text
                                            .trim(),
                                      );
                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showErrorPopup(
                                          e.toString());
                                    }
                                    setState(() =>
                                        _loading = false);
                                  },
                            child: _loading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "Créer un compte",
                                    style: TextStyle(
                                        color: Colors.white),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? error,
  }) {
    return Column(
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: const Color(0xFFE4FDE1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding:
                const EdgeInsets.only(top: 5, left: 10),
            child: Text(
              error,
              style: const TextStyle(
                  color: Colors.red, fontSize: 12),
            ),
          ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback toggle,
    String? error,
  }) {
    return Column(
      children: [
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: toggle,
            ),
            filled: true,
            fillColor: const Color(0xFFE4FDE1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding:
                const EdgeInsets.only(top: 5, left: 10),
            child: Text(
              error,
              style: const TextStyle(
                  color: Colors.red, fontSize: 12),
            ),
          ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }
}
