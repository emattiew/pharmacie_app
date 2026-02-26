import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../dashboard/dashboard_screen.dart';
import 'register_screen.dart';
import 'package:pharmacie_app/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _loading = false;

  String? _emailError;
  String? _passwordError;

  bool _isValidEmail(String email) {
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(email);
  }

  void _validateInputs() {
    setState(() {
      _emailError = null;
      _passwordError = null;

      if (_emailController.text.trim().isEmpty) {
        _emailError = "L'adresse e-mail est obligatoire";
      } else if (!_isValidEmail(_emailController.text.trim())) {
        _emailError = "Adresse e-mail invalide";
      }

      if (_passwordController.text.trim().isEmpty) {
        _passwordError = "Le mot de passe est obligatoire";
      }
    });
  }

  void _showLoginErrorPopup(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Erreur de connexion"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // close popup
            },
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
        actions: [
          Row(
            children: [
              const Text(
                "Vous n'avez pas de compte ? ",
                style: TextStyle(color: Colors.white),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RegisterScreen(),
                    ),
                  );
                },
                child: const Text(
                  "S'inscrire",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 15),
            ],
          )
        ],
      ),
      body: Stack(
        children: [
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryGreen, secondaryGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 80),
              ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Image.asset(
                  "assets/images/pharma.jpg",
                  height: 55,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "PharmaCare",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(30, 30, 30, 30),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Bienvenue !",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "Saisissez vos informations ci-dessous",
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 20),

                          // EMAIL
                          TextField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              hintText: "Adresse e-mail",
                              prefixIcon:
                                  const Icon(Icons.email_outlined),
                              filled: true,
                              fillColor: lightFill,
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(15),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          if (_emailError != null)
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 5, left: 10),
                              child: Text(
                                _emailError!,
                                style: const TextStyle(
                                    color: Colors.red, fontSize: 12),
                              ),
                            ),

                          const SizedBox(height: 15),

                          // PASSWORD
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              hintText: "Mot de passe",
                              prefixIcon:
                                  const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword =
                                        !_obscurePassword;
                                  });
                                },
                              ),
                              filled: true,
                              fillColor: lightFill,
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(15),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          if (_passwordError != null)
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 5, left: 10),
                              child: Text(
                                _passwordError!,
                                style: const TextStyle(
                                    color: Colors.red, fontSize: 12),
                              ),
                            ),

                          const SizedBox(height: 15),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(15),
                                ),
                              ),
                              onPressed: _loading
                                  ? null
                                  : () async {
                                      _validateInputs();

                                      if (_emailError != null ||
                                          _passwordError != null) {
                                        return;
                                      }

                                      setState(() => _loading = true);

                                      try {
                                            await AuthService.login(
                                              _emailController.text.trim(),
                                              _passwordController.text.trim(),
                                            );

                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const DashboardScreen(),
                                          ),
                                        );
                                      } catch (e) {
                                         _showLoginErrorPopup(
                                                  "Email ou mot de passe incorrect",
                                                );
                                      }

                                      setState(() => _loading = false);
                                    },
                              child: Ink(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      primaryGreen,
                                      secondaryGreen
                                    ],
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(15),
                                ),
                                child: const Center(
                                  child: Text(
                                    "Se connecter",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }



  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
