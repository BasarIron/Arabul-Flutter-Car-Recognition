import 'package:arac_tanima1/theme/app_theme.dart';
import 'package:flutter/material.dart';

import '../models/car_record.dart';
import '../services/database_service.dart';
import 'home_screen.dart';
import 'liked_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  List<CarRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final loaded = await DatabaseService.instance.getAllRecords();
    if (!mounted) return;
    setState(() {
      _records = loaded;
    });
  }

  Future<void> _addRecord(CarRecord record) async {
    setState(() {
      _records.insert(0, record);
    });
    await DatabaseService.instance.insertRecord(record);
  }

  Future<void> _toggleLike(CarRecord record) async {
    setState(() {
      record.isLiked = !record.isLiked;
    });
    await DatabaseService.instance.updateFlags(record);
  }

  // Future<void> _updateNote(CarRecord record, String? note) async {
  //   final cleaned = (note == null || note.trim().isEmpty) ? null : note.trim();
  //   setState(() {
  //     record.note = cleaned;
  //   });
  //   await DatabaseService.instance.updateNote(record.id, cleaned);
  // }

  Future<void> _deleteRecord(CarRecord record) async {
    setState(() {
      _records.removeWhere((r) => r.id == record.id);
    });
    await DatabaseService.instance.deleteRecord(record);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${record.gorunenAd} silindi.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final likedRecords = _records.where((r) => r.isLiked).toList();

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: [
          HomeScreen(
            key: _homeKey,
            onRecordCreated: _addRecord,
            onToggleLike: _toggleLike,
          ),
          LikedScreen(
            records: likedRecords,
            onDelete: _deleteRecord,
          ),
        ],),
      ),
      floatingActionButton: SizedBox(
        width: 70,
        height: 70,
        child: FloatingActionButton(onPressed: () {
          setState(() => _currentIndex = 0);
          _homeKey.currentState?.openCamera();
        },
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 6,
          shape: const CircleBorder(),
          child: Icon(Icons.camera_alt_rounded,size: 30,),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 12,
        shadowColor: Colors.black12,
        shape: const CircularNotchedRectangle(),
        notchMargin: 15,
        height: 80,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.explore_outlined,
              activeIcon: Icons.explore_rounded,
              label: 'Keşfet',
              isActive: _currentIndex == 0,
              onTap: () => setState(() => _currentIndex = 0),
            ),
            const SizedBox(width: 30,),
            _NavItem(
              icon: Icons.garage_outlined,
              activeIcon: Icons.garage_rounded,
              label: 'Garajım',
              badgeCount: likedRecords.length,
              isActive: _currentIndex == 1,
              onTap: () => setState(() => _currentIndex = 1),
            ),
          ],
        ),
      ),
    );
  }
}
class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.textMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Badge(
              isLabelVisible: badgeCount > 0,
              backgroundColor: AppColors.primary,
              label: Text('$badgeCount'),
              child: Icon(isActive ? activeIcon : icon, color: color, size: 26),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
