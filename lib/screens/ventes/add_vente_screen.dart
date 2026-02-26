import 'package:flutter/material.dart';
import '../../models/vente_item.dart';
import '../../models/vente.dart';
import '../../services/vente_service.dart';
import '../../models/client.dart';
import '../../models/medicament.dart';
import '../../services/client_service.dart';
import '../../services/medicament_service.dart';

class AddVenteScreen extends StatefulWidget {
  const AddVenteScreen({super.key});

  @override
  State<AddVenteScreen> createState() => _AddVenteScreenState();
}

class _AddVenteScreenState extends State<AddVenteScreen> {
  Client? selectedClient;
  List<VenteItem> cart = [];

  List<Client> clients = [];
  List<Medicament> medicaments = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    clients = await ClientService.getAllClients();
    medicaments = await MedicamentService.getAll();
    setState(() {});
  }

  /// ✅ ADD / INCREASE MEDICAMENT
  void addMedicament(Medicament med) {
    final index =
        cart.indexWhere((e) => e.medicamentId == med.id);

    if (index >= 0) {
      final item = cart[index];
      cart[index] = VenteItem(
        medicamentId: item.medicamentId,
        medicamentName: item.medicamentName,
        quantite: item.quantite + 1, // ✅ rebuild
        prix: item.prix,
      );
    } else {
      cart.add(
        VenteItem(
          medicamentId: med.id,
          medicamentName: med.name,
          quantite: 1,
          prix: med.price,
        ),
      );
    }
    setState(() {});
  }

  double get total =>
      cart.fold(0, (sum, item) => sum + item.total);

  Future<void> saveVente() async {
    if (selectedClient == null || cart.isEmpty) return;

    final vente = Vente(
      id: 0,
      clientId: selectedClient!.id,
      clientName:
          "${selectedClient!.nom} ${selectedClient!.prenom}", // ✅ FIX
      date: DateTime.now(),
      items: cart,
    );

    await VenteService.create(vente);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nouvelle Vente")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<Client>(
              hint: const Text("Choisir un client"),
              items: clients
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text("${c.nom} ${c.prenom}"),
                    ),
                  )
                  .toList(),
              onChanged: (v) =>
                  setState(() => selectedClient = v),
            ),
            const SizedBox(height: 20),
            const Text("Médicaments"),
            ...medicaments.map(
              (m) => ListTile(
                title: Text(m.name),
                trailing: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => addMedicament(m),
                ),
              ),
            ),
            const Divider(),
            const Text("Panier"),
            ...cart.map(
              (i) => ListTile(
                title: Text(i.medicamentName),
                trailing: Text(
                  "${i.quantite} x ${i.prix} = ${i.total}",
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Total: $total MRU",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveVente,
              child: const Text("Valider la vente"),
            )
          ],
        ),
      ),
    );
  }
}