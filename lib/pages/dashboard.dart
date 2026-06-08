import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'login.dart';
import 'menu_detail.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.namaCabang});

  final String namaCabang;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<DashboardMenu>> _menusFuture;

  @override
  void initState() {
    super.initState();
    _menusFuture = ApiService.getDashboardMenus();
  }

  IconData _iconFromName(String iconName) {
    switch (iconName) {
      case 'assignment':
        return Icons.assignment_outlined;
      case 'store':
        return Icons.storefront_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  void _openMenu(DashboardMenu menu) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MenuDetailPage(
          title: menu.title,
          description: menu.description,
          icon: _iconFromName(menu.iconName),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9DD6E2),
      body: SafeArea(
        child: Column(
          children: [
            _DashboardBar(
              onLogout: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isTablet = constraints.maxWidth >= 700;

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      isTablet ? 48 : 20,
                      24,
                      isTablet ? 48 : 20,
                      24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 920),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SearchField(isTablet: isTablet),
                            const SizedBox(height: 22),
                            _HeadlineCard(
                              namaCabang: widget.namaCabang,
                              isTablet: isTablet,
                            ),
                            const SizedBox(height: 28),
                            const Text(
                              'Menu Utama',
                              style: TextStyle(
                                color: Color(0xFF2F3D92),
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FutureBuilder<List<DashboardMenu>>(
                              future: _menusFuture,
                              builder: (context, snapshot) {
                                final menus = snapshot.data ??
                                    const [
                                      DashboardMenu(
                                        title: 'Produk',
                                        description:
                                            'Laman ini berisi jenis, ukuran, dan harga produk',
                                        iconName: 'inventory',
                                      ),
                                      DashboardMenu(
                                        title: 'Pelaporan',
                                        description:
                                            'Laman ini berisi data produk yang ada di pusat dan cabang',
                                        iconName: 'assignment',
                                      ),
                                      DashboardMenu(
                                        title: 'Cabang',
                                        description:
                                            'Laman ini berisi tentang informasi semua cabang',
                                        iconName: 'store',
                                      ),
                                    ];

                                return SizedBox(
                                  height: isTablet ? 270 : 220,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: menus.length,
                                    separatorBuilder: (context, index) =>
                                        SizedBox(width: isTablet ? 28 : 16),
                                    itemBuilder: (context, index) {
                                      final menu = menus[index];
                                      return _MenuCard(
                                        menu: menu,
                                        width: isTablet ? 200 : 150,
                                        icon: _iconFromName(menu.iconName),
                                        onTap: () => _openMenu(menu),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: const Text(
                'AJIB DARAKAH',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBar extends StatelessWidget {
  const _DashboardBar({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.white,
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Image.asset(
              'assets/images/logo_ajib.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Row(
                  children: [
                    Icon(
                      Icons.water_drop_rounded,
                      color: Color(0xFF2F3D92),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'AJIB',
                      style: TextStyle(
                        color: Color(0xFF2F3D92),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const Spacer(),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.black87),
            onSelected: (value) {
              if (value == 'logout') {
                onLogout();
              }
            },
            itemBuilder: (context) {
              return const [
                PopupMenuItem(
                  value: 'logout',
                  child: Text('Keluar'),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.isTablet});

  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 34,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari Produk',
                prefixIcon: const Icon(Icons.search, size: 16),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.55),
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Colors.white),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Colors.white),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        CircleAvatar(
          radius: 17,
          backgroundColor: const Color(0xFF4E8CA8),
          child: Icon(
            Icons.search_rounded,
            size: isTablet ? 18 : 16,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _HeadlineCard extends StatelessWidget {
  const _HeadlineCard({
    required this.namaCabang,
    required this.isTablet,
  });

  final String namaCabang;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 24 : 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: isTablet ? 34 : 26,
            backgroundColor: Colors.white,
            child: const Icon(
              Icons.storefront_outlined,
              color: Color(0xFF2F3D92),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $namaCabang',
                  style: TextStyle(
                    color: const Color(0xFF2F3D92),
                    fontSize: isTablet ? 24 : 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pantau produk, laporan, dan informasi cabang dari satu tempat.',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.menu,
    required this.width,
    required this.icon,
    required this.onTap,
  });

  final DashboardMenu menu;
  final double width;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFC4ECF3),
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: width >= 180 ? 48 : 38,
              backgroundColor: Colors.white.withValues(alpha: 0.65),
              child: Icon(
                icon,
                color: const Color(0xFF2F3D92),
                size: width >= 180 ? 42 : 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              menu.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.black,
                fontSize: width >= 180 ? 20 : 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              menu.description,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 11,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
