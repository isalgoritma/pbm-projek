import 'package:flutter/material.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  static const Color _primaryGreen = Color(0xFF2D6A2D);

  // 0 = Home, 1 = Manajemen Siklus, 2 = Berbagi & Tukar, 3 = Monitoring, 4 = Edukasi
  final List<Map<String, dynamic>> _menus = const [
    {'icon': Icons.home_outlined, 'label': 'Beranda', 'route': '/'},
    {'icon': Icons.eco_outlined, 'label': 'Siklus', 'route': '/input-limbah'},
    {'icon': Icons.swap_horiz, 'label': 'Berbagi', 'route': '/sharing'},
    {'icon': Icons.bar_chart_outlined, 'label': 'Monitor', 'route': '/monitoring'},
    {'icon': Icons.menu_book_outlined, 'label': 'Edukasi', 'route': '/education'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_menus.length, (index) {
          final menu = _menus[index];
          final isActive = index == currentIndex;

          return GestureDetector(
            onTap: () {
              if (index == currentIndex) return; 

              if (menu['route'] != null) {
                if (index == 0) {
                  // Home: pop sampai root
                  Navigator.of(context).popUntil((route) => route.isFirst);
                } else {
                  // Lainnya: pushNamed (replace yang ada di stack)
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    menu['route'],
                    (route) => route.isFirst,
                  );
                }
              } else {
                // Kalau belum ada route (Edukasi)
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fitur Edukasi segera hadir!')),
                );
              }
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  menu['icon'],
                  color: isActive ? _primaryGreen : const Color(0xFF888888),
                  size: 26,
                ),
                const SizedBox(height: 4),
                Text(
                  menu['label'],
                  style: TextStyle(
                    fontSize: 11,
                    color: isActive ? _primaryGreen : const Color(0xFF888888),
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (isActive)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: _primaryGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}