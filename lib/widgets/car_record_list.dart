import 'dart:io';

import 'package:flutter/material.dart';

import '../models/car_record.dart';
import 'quick_links_widget.dart';

class CarRecordList extends StatelessWidget {
  final List<CarRecord> records;
  final IconData emptyIcon;
  final String emptyText;
  final ValueChanged<CarRecord> onToggleLike;
  final ValueChanged<CarRecord> onToggleSave;

  const CarRecordList({
    super.key,
    required this.records,
    required this.emptyIcon,
    required this.emptyText,
    required this.onToggleLike,
    required this.onToggleSave,
  });

  void _showQuickLinksSheet(BuildContext context, CarRecord item) {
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
            Icon(emptyIcon, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              emptyText,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: records.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = records[index];
        final saat =
            '${item.tarih.hour.toString().padLeft(2, '0')}:${item.tarih.minute.toString().padLeft(2, '0')}';

        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showQuickLinksSheet(context, item),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 88,
                  child: Image.file(
                    File(item.imagePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.directions_car),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.gorunenAd,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '%${(item.guven * 100).toStringAsFixed(1)} güven • $saat',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => onToggleLike(item),
                  icon: Icon(
                    item.isLiked ? Icons.favorite : Icons.favorite_border,
                    color: item.isLiked ? Colors.red : null,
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
