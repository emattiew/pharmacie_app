import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../models/medicament.dart';
import '../../services/medicament_service.dart';
import 'add_medicament_screen.dart';

class MedicamentsScreen extends StatefulWidget {
  const MedicamentsScreen({super.key});

  @override
  State<MedicamentsScreen> createState() => _MedicamentsScreenState();
}

class _MedicamentsScreenState extends State<MedicamentsScreen> {
  List<Medicament> medicaments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    loadMedicaments();
  }

  Future<void> loadMedicaments() async {
    setState(() => _loading = true);
    medicaments = await MedicamentService.getAll();
    setState(() => _loading = false);
  }

  Future<bool> confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Confirmer"),
            content: const Text(
              "Voulez-vous vraiment supprimer ce médicament ?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Non"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Oui"),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _openPopup({Medicament? med}) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => Dialog(
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: AddMedicamentScreen(
          existingMedicament: med == null
              ? null
              : {
                  "name": med.name,
                  "description": med.description,
                  "price": med.price,
                },
        ),
      ),
    );

    if (result != null) {
      if (med == null) {
        await MedicamentService.create(
          Medicament(
            id: 0,
            name: result['name'],
            description: result['description'],
            price: result['price'],
          ),
        );
      } else {
        await MedicamentService.update(
          med.id,
          Medicament(
            id: med.id,
            name: result['name'],
            description: result['description'],
            price: result['price'],
          ),
        );
      }
      loadMedicaments();
    }
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF90CF8E);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FFF4),
      appBar: AppBar(
        title: const Text("Médicaments"),
        centerTitle: true,
        backgroundColor: green,
        elevation: 0,
      ),
      body: _loading
          ? _buildShimmer(context)
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: medicaments.length,
              itemBuilder: (_, index) {
                final med = medicaments[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.97),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: green.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        CupertinoIcons.capsule,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                    title: Text(
                      med.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        "${med.description}\nPrix : ${med.price} MRU",
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            CupertinoIcons.pencil,
                            color: Colors.orange,
                          ),
                          onPressed: () => _openPopup(med: med),
                        ),
                        IconButton(
                          icon: const Icon(
                            CupertinoIcons.trash,
                            color: Colors.redAccent,
                          ),
                          onPressed: () async {
                            final ok =
                                await confirmDelete(context);
                            if (!ok) return;

                            try {
                              await MedicamentService.delete(
                                  med.id);

                              if (!mounted) return;

                              setState(() {
                                medicaments.removeWhere(
                                  (m) => m.id == med.id,
                                );
                              });

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      "Médicament supprimé"),
                                ),
                              );
                            } catch (e) {
                              if (!mounted) return;

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content:
                                      Text(e.toString()),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: green,
        child:
            const Icon(CupertinoIcons.add, color: Colors.white),
        onPressed: () => _openPopup(),
      ),
    );
  }

  /// -------- SMART SHIMMER ----------
  Widget _buildShimmer(BuildContext context) {
    final itemCount =
        (MediaQuery.of(context).size.height / 110).floor();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      itemBuilder: (_, __) {
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const SizedBox(width: 20),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 140,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 200,
                      color: Colors.grey.shade200,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
        );
      },
    );
  }
}