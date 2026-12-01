import 'dart:io';

import 'package:flutter/material.dart';

import '../models/car_record.dart';
import '../widgets/quick_links_widget.dart';

class LikedScreen extends StatelessWidget {
  final List<CarRecord> records;
  final ValueChanged<CarRecord> onDelete;

  const LikedScreen({
    super.key,
    required this.records,
    required this.onDelete,
  });

  Future<void> _confirmDelete(BuildContext context, CarRecord item) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kaydı Sil'),
        content: Text(
          '${item.gorunenAd} kaydı veritabanından kalıcı olarak silinecek. Emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (approved == true) {
      onDelete(item);
    }
  }

  void _showQuickLinks(BuildContext context, CarRecord item) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.gorunenAd,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '%${(item.guven * 100).toStringAsFixed(1)} güven',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),
            QuickLinksWidget(carName: item.gorunenAd),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Henüz beğendiğiniz bir araç yok.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: records.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final item = records[index];

        return Card(
          clipBehavior: Clip.antiAlias,
          elevation: 2,
          child: InkWell(
            onTap: () => _showQuickLinks(context, item),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Arka plan araç fotoğrafı
                Image.file(
                  File(item.imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.directions_car, size: 40),
                  ),
                ),

                // Alt yazı okunabilirliği için koyu geçiş
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black26,
                        Colors.transparent,
                        Colors.black87,
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),

                // Üst aksiyon butonları (Beğeni kaldır & Sil)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Row(
                    children: [
                      _CircleActionButton(
                        icon: Icons.delete_outline,
                        iconColor: Colors.white,
                        tooltip: 'Kalıcı sil',
                        onTap: () => _confirmDelete(context, item),
                      ),
                    ],
                  ),
                ),

                // Alt araç adı ve güven skoru
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.gorunenAd,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '%${(item.guven * 100).toStringAsFixed(1)} güven',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleActionButton({
    required this.icon,
    required this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 18, color: iconColor),
          ),
        ),
      ),
    );
  }
}
