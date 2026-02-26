import 'package:flutter/material.dart';
import '../../services/vente_service.dart';
import '../../services/client_service.dart';
import '../../services/medicament_service.dart';

class StatistiquesScreen extends StatefulWidget {
  const StatistiquesScreen({super.key});

  @override
  State<StatistiquesScreen> createState() => _StatistiquesScreenState();
}

class _StatistiquesScreenState extends State<StatistiquesScreen> {
  bool _loading = true;

  int totalVentes = 0;
  double chiffreAffaires = 0;
  int totalClients = 0;
  int totalMedicaments = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loading = true);

    final ventes = await VenteService.getAll();
    final clients = await ClientService.getAllClients();
    final medicaments = await MedicamentService.getAll();

    totalVentes = ventes.length;
    totalClients = clients.length;
    totalMedicaments = medicaments.length;
    chiffreAffaires = ventes.fold(0, (sum, v) => sum + v.total);

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF90CF8E);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FFF4),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Statistiques"),
        centerTitle: true,
        backgroundColor: green,
        elevation: 0,
      ),
      body: _loading
          ? _buildShimmer()
          : Padding(
              padding: const EdgeInsets.all(20),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _AnimatedStatCard(
                    icon: Icons.attach_money,
                    title: "Chiffre d’affaires",
                    value: "${chiffreAffaires.toStringAsFixed(2)} MRU",
                    color: green,
                  ),
                  _AnimatedStatCard(
                    icon: Icons.receipt_long,
                    title: "Ventes",
                    value: totalVentes.toString(),
                    color: Colors.blue,
                  ),
                  _AnimatedStatCard(
                    icon: Icons.people,
                    title: "Clients",
                    value: totalClients.toString(),
                    color: Colors.orange,
                  ),
                  _AnimatedStatCard(
                    icon: Icons.medication,
                    title: "Médicaments",
                    value: totalMedicaments.toString(),
                    color: Colors.purple,
                  ),
                ],
              ),
            ),
    );
  }

 
  Widget _buildShimmer() {
    return GridView.count(
      padding: const EdgeInsets.all(20),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: List.generate(
        4,
        (_) => Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
    );
  }
}


class _AnimatedStatCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _AnimatedStatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  State<_AnimatedStatCard> createState() => _AnimatedStatCardState();
}

class _AnimatedStatCardState extends State<_AnimatedStatCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed
              ? 0.95
              : _hovered
                  ? 1.05
                  : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(_hovered ? 0.14 : 0.08),
                  blurRadius: _hovered ? 18 : 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.color,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}