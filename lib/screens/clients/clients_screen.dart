import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pharmacie_app/models/client.dart';
import 'package:pharmacie_app/services/client_service.dart';
import 'add_client_screen.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  List<Client> clients = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    try {
      final data = await ClientService.getAllClients();
      setState(() {
        clients = data;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur chargement clients")),
      );
    }
  }

  /// ---------- CONFIRM DELETE ----------
  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text("Confirmation"),
            content:
                const Text("Voulez-vous vraiment supprimer ce client ?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Annuler"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Confirmer"),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _deleteClient(Client client) async {
    try {
      await ClientService.deleteClient(client.id);
      setState(() => clients.remove(client));
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur suppression client")),
      );
    }
  }

  Future<void> _openClientPopup({Client? client}) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => Dialog(
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: AddClientScreen(
          existingClient: client == null
              ? null
              : {
                  "nom": client.nom,
                  "prenom": client.prenom,
                  "telephone": client.telephone,
                  "email": client.email,
                  "imagePath": client.imagePath,
                  "imageBytes": client.imageBytes,
                },
        ),
      ),
    );

    if (result != null) {
      try {
        if (client == null) {
          final newClient = Client(
            id: 0,
            nom: result["nom"],
            prenom: result["prenom"],
            telephone: result["telephone"],
            email: result["email"],
            imagePath: result["imagePath"],
            imageBytes: result["imageBytes"],
          );

          final created =
              await ClientService.createClient(newClient);

          setState(() {
            clients.add(
              Client(
                id: created.id,
                nom: created.nom,
                prenom: created.prenom,
                telephone: created.telephone,
                email: created.email,
                imagePath: newClient.imagePath,
                imageBytes: newClient.imageBytes,
              ),
            );
          });
        } else {
          final updatedClient = Client(
            id: client.id,
            nom: result["nom"],
            prenom: result["prenom"],
            telephone: result["telephone"],
            email: result["email"],
            imagePath: result["imagePath"] ?? client.imagePath,
            imageBytes: result["imageBytes"] ?? client.imageBytes,
          );

          final updated = await ClientService.updateClient(
            client.id,
            updatedClient,
          );

          setState(() {
            final index =
                clients.indexWhere((c) => c.id == client.id);
            clients[index] = Client(
              id: updated.id,
              nom: updated.nom,
              prenom: updated.prenom,
              telephone: updated.telephone,
              email: updated.email,
              imagePath: updatedClient.imagePath,
              imageBytes: updatedClient.imageBytes,
            );
          });
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _showDetails(Client client) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 30, vertical: 80),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: const Color(0xFFE4FDE1),
                backgroundImage: client.imageBytes != null
                    ? MemoryImage(client.imageBytes!)
                    : (client.imagePath != null
                        ? FileImage(File(client.imagePath!))
                        : null),
                child: client.imageBytes == null &&
                        client.imagePath == null
                    ? const Icon(
                        CupertinoIcons.person,
                        size: 40,
                        color: Color(0xFF90CF8E),
                      )
                    : null,
              ),
              const SizedBox(height: 15),
              Text(
                "${client.nom} ${client.prenom}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text("Téléphone : ${client.telephone}"),
              const SizedBox(height: 6),
              Text("Email : ${client.email}"),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF90CF8E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text("Fermer"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF90CF8E);

    return Scaffold(
      appBar: AppBar(title: const Text("Clients")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: clients.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                final client = clients[index];
                bool isHovered = false;

                return StatefulBuilder(
                  builder: (context, setHover) {
                    return MouseRegion(
                      onEnter: (_) =>
                          setHover(() => isHovered = true),
                      onExit: (_) =>
                          setHover(() => isHovered = false),
                      child: AnimatedContainer(
                        duration:
                            const Duration(milliseconds: 200),
                        transform: isHovered
                            ? (Matrix4.identity()..scale(1.04))
                            : Matrix4.identity(),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isHovered
                                ? const [
                                    Color(0xFFDFF5DE),
                                    Colors.white,
                                  ]
                                : const [
                                    Color(0xFFE8F7E6),
                                    Colors.white,
                                  ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius:
                              BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(
                                  isHovered ? 0.18 : 0.12),
                              blurRadius:
                                  isHovered ? 20 : 14,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor:
                                  const Color(0xFFE4FDE1),
                              backgroundImage:
                                  client.imageBytes != null
                                      ? MemoryImage(
                                          client.imageBytes!)
                                      : (client.imagePath !=
                                              null
                                          ? FileImage(File(
                                              client.imagePath!))
                                          : null),
                              child: client.imageBytes ==
                                          null &&
                                      client.imagePath ==
                                          null
                                  ? const Icon(
                                      CupertinoIcons.person,
                                      color: primaryGreen,
                                      size: 28,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "${client.nom} ${client.prenom}",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.info_circle,
                                    color: primaryGreen,
                                  ),
                                  onPressed: () =>
                                      _showDetails(client),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.pencil,
                                    color: Colors.orange,
                                  ),
                                  onPressed: () =>
                                      _openClientPopup(
                                          client: client),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.trash,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    final ok =
                                        await _confirmDelete(
                                            context);
                                    if (ok) {
                                      _deleteClient(client);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryGreen,
        onPressed: () => _openClientPopup(),
        child:
            const Icon(CupertinoIcons.add, color: Colors.white),
      ),
    );
  }
}