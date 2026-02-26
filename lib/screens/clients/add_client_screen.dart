import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddClientScreen extends StatefulWidget {
  final Map<String, dynamic>? existingClient;

  const AddClientScreen({super.key, this.existingClient});

  @override
  State<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends State<AddClientScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _emailController = TextEditingController();

  File? _selectedImage;
  Uint8List? _webImage;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.existingClient != null) {
      _nomController.text = widget.existingClient!["nom"];
      _prenomController.text = widget.existingClient!["prenom"];
      _telephoneController.text =
          widget.existingClient!["telephone"];
      _emailController.text = widget.existingClient!["email"];

      if (kIsWeb) {
        _webImage = widget.existingClient!["imageBytes"];
      } else {
        final imagePath = widget.existingClient!["imagePath"];
        if (imagePath != null) {
          _selectedImage = File(imagePath);
        }
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? picked =
        await _picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _webImage = bytes;
          _selectedImage = null;
        });
      } else {
        setState(() {
          _selectedImage = File(picked.path);
          _webImage = null;
        });
      }
    }
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFE8F7E6),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF90CF8E);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                widget.existingClient == null
                    ? "Ajouter Client"
                    : "Modifier Client",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFFE4FDE1),
                  backgroundImage: kIsWeb
                      ? (_webImage != null
                          ? MemoryImage(_webImage!)
                          : null)
                      : (_selectedImage != null
                          ? FileImage(_selectedImage!)
                          : null),
                  child: (_selectedImage == null && _webImage == null)
                      ? const Icon(
                          CupertinoIcons.camera,
                          size: 32,
                          color: primaryGreen,
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Appuyez pour ajouter une image",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _nomController,
                style: const TextStyle(fontSize: 14),
                decoration: _decoration("Nom"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: _prenomController,
                style: const TextStyle(fontSize: 14),
                decoration: _decoration("Prénom"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: _telephoneController,
                style: const TextStyle(fontSize: 14),
                decoration: _decoration("Téléphone"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),

              const SizedBox(height: 10),

              /// EMAIL VALIDATION
              TextFormField(
                controller: _emailController,
                style: const TextStyle(fontSize: 14),
                decoration: _decoration("Email"),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return "Champ requis";
                  }
                  final emailRegex =
                      RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
                  if (!emailRegex.hasMatch(v)) {
                    return "Email invalide";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    padding: const EdgeInsets.all(14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      Navigator.pop(context, {
                        "nom": _nomController.text,
                        "prenom": _prenomController.text,
                        "telephone": _telephoneController.text,
                        "email": _emailController.text,
                        "imagePath":
                            kIsWeb ? null : _selectedImage?.path,
                        "imageBytes": _webImage,
                      });
                    }
                  },
                  child: Text(
                    widget.existingClient == null
                        ? "Ajouter"
                        : "Modifier",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}