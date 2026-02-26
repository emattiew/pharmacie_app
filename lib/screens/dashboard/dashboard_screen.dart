import 'package:flutter/material.dart';
import '../medicaments/medicaments_screen.dart';
import '../clients/clients_screen.dart';
import '../ventes/ventes_screen.dart';
import '../statistique/statistiques_screen.dart';
import '../auth/login_screen.dart';
import '../../main.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF90CF8E);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, bottom: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF90CF8E),
                    Color(0xFFA7DCA5),
                  ],
                ),
              ),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Color(0xFF90CF8E),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Admin Pharmacie",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            _drawerItem(
              context,
              Icons.dashboard,
              "Tableau de bord",
              const DashboardScreen(),
            ),
            _drawerItem(
              context,
              Icons.medication,
              "Médicaments",
              const MedicamentsScreen(),
            ),
            _drawerItem(
              context,
              Icons.people,
              "Clients",
              const ClientsScreen(),
            ),
            _drawerItem(
              context,
              Icons.shopping_cart,
              "Ventes",
              const VentesScreen(),
            ),
            _drawerItem(
              context,
              Icons.bar_chart,
              "Statistiques",
              const StatistiquesScreen(),
            ),

            SwitchListTile(
              title: const Text("Mode sombre"),
              value: Theme.of(context).brightness == Brightness.dark,
              onChanged: (value) {
                PharmacieApp.of(context).toggleTheme(value);
              },
              secondary: const Icon(Icons.dark_mode),
            ),

            const Divider(),

            _drawerItem(
              context,
              Icons.logout,
              "Déconnexion",
              const LoginScreen(),
            ),
          ],
        ),
      ),

      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Tableau de bord",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 25),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: const [
                  _AnimatedCard(
                    icon: Icons.medication,
                    title: "Médicaments",
                    page: MedicamentsScreen(),
                  ),
                  _AnimatedCard(
                    icon: Icons.people,
                    title: "Clients",
                    page: ClientsScreen(),
                  ),
                  _AnimatedCard(
                    icon: Icons.shopping_cart,
                    title: "Ventes",
                    page: VentesScreen(),
                  ),
                  _AnimatedCard(
                    icon: Icons.bar_chart,
                    title: "Statistiques",
                    page: StatistiquesScreen(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    Widget page,
  ) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF90CF8E)),
      title: Text(title),
      onTap: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
    );
  }
}

class _AnimatedCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final Widget page;

  const _AnimatedCard({
    required this.icon,
    required this.title,
    required this.page,
  });

  @override
  State<_AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<_AnimatedCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF90CF8E);
    const lightFill = Color(0xFFE4FDE1);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => widget.page),
          );
        },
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
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                    _hovered ? 0.12 : 0.05,
                  ),
                  blurRadius: _hovered ? 18 : 12,
                  offset: const Offset(0, 6),
                )
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: lightFill,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.icon,
                    size: 35,
                    color: primaryGreen,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}