import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/vente.dart';
import '../../services/vente_service.dart';
import 'add_vente_screen.dart';

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class VentesScreen extends StatefulWidget {
  const VentesScreen({super.key});

  @override
  State<VentesScreen> createState() => _VentesScreenState();
}

class _VentesScreenState extends State<VentesScreen> {
  List<Vente> ventes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    loadVentes();
  }

  Future<void> loadVentes() async {
    setState(() => _loading = true);
    ventes = await VenteService.getAll();
    setState(() => _loading = false);
  }

  Future<bool> confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Confirmer"),
            content:
                const Text("Voulez-vous vraiment annuler cette vente ?"),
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

  /// -------- DETAILS POPUP ----------
  void _showDetails(Vente v) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text("Détails de la vente"),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow("Client", v.clientName),
                _detailRow(
                  "Date",
                  "${v.date.day}/${v.date.month}/${v.date.year}",
                ),

                const SizedBox(height: 14),
                const Text(
                  "Médicaments",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                ...v.items.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F7E6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.medicamentName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text("Quantité : ${item.quantite}"),
                        Text("Prix unitaire : ${item.prix} MRU"),
                        Text("Total ligne : ${item.total} MRU"),
                      ],
                    ),
                  ),
                ),

                const Divider(height: 24),

                _detailRow(
                  "Total général",
                  "${v.total} MRU",
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label : ",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  /// -------- REAL EXCEL EXPORT ----------
  Future<void> _exportToExcel() async {
    final excel = Excel.createExcel();
    final sheet = excel['Ventes'];

    sheet.appendRow([
      'Vente ID',
      'Client',
      'Date',
      'Médicament',
      'Quantité',
      'Prix',
      'Total ligne',
    ]);

    for (final v in ventes) {
      for (final item in v.items) {
        sheet.appendRow([
          v.id.toString(),
          v.clientName,
          "${v.date.day}/${v.date.month}/${v.date.year}",
          item.medicamentName,
          item.quantite.toString(),
          item.prix.toString(),
          item.total.toString(),
        ]);
      }
    }

    final bytes = excel.encode();
    if (bytes == null) return;

    if (kIsWeb) {
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute("download", "ventes.xlsx")
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/ventes.xlsx');
      await file.writeAsBytes(bytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Exporté : ${file.path}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF90CF8E);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FFF4),
      appBar: AppBar(
        title: const Text("Ventes"),
        centerTitle: true,
        backgroundColor: green,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? _buildShimmer()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: ventes.length,
                    itemBuilder: (_, i) {
                      final v = ventes[i];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.96),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(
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
                              Icons.receipt_long,
                              color: Color(0xFF4CAF50),
                            ),
                          ),
                          title: Text(
                            v.clientName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            "Total : ${v.total} MRU",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.info_outline,
                                  color: green,
                                ),
                                onPressed: () => _showDetails(v),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () async {
                                  final ok =
                                      await confirmDelete(context);
                                  if (ok) {
                                    await VenteService.delete(v.id);
                                    loadVentes();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          if (!_loading && ventes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                width: 220,
                height: 42,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.table_chart, size: 18),
                  label: const Text(
                    "Exporter Excel",
                    style: TextStyle(fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _exportToExcel,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: green,
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddVenteScreen(),
            ),
          );
          loadVentes();
        },
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (_, __) {
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(18),
          ),
        );
      },
    );
  }
}