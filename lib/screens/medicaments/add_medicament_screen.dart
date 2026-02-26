import 'package:flutter/material.dart';

class AddMedicamentScreen extends StatefulWidget {
  final Map<String, dynamic>? existingMedicament;

  const AddMedicamentScreen({super.key, this.existingMedicament});

  @override
  State<AddMedicamentScreen> createState() =>
      _AddMedicamentScreenState();
}

class _AddMedicamentScreenState extends State<AddMedicamentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existingMedicament != null) {
      _nameController.text =
          widget.existingMedicament!["name"];
      _descriptionController.text =
          widget.existingMedicament!["description"];
      _priceController.text =
          widget.existingMedicament!["price"].toString();
    }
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existingMedicament == null
                    ? "Ajouter Médicament"
                    : "Modifier Médicament",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Nom du médicament",
                  filled: true,
                  fillColor: Color(0xFFE8F7E6),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.all(Radius.circular(18)),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: "Description",
                  filled: true,
                  fillColor: Color(0xFFE8F7E6),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.all(Radius.circular(18)),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Prix (MRU)",
                  filled: true,
                  fillColor: Color(0xFFE8F7E6),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.all(Radius.circular(18)),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) =>
                    double.tryParse(v ?? "") == null
                        ? "Prix invalide"
                        : null,
              ),

              const SizedBox(height: 30),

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
                        "name": _nameController.text,
                        "description":
                            _descriptionController.text,
                        "price":
                            double.parse(_priceController.text),
                      });
                    }
                  },
                  child: Text(
                    widget.existingMedicament == null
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