import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/url_launcher_service.dart';
import '../theme/app_theme.dart';

class QuickLinksWidget extends StatelessWidget {
  final String carName;

  const QuickLinksWidget({super.key, required this.carName});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickTile(
            icon: Icons.sell_outlined,
            label: 'Sahibinden',
            onTap: () => UrlLauncherService.openExternalUrl(
              context,
              UrlLauncherService.sahibindenUrl(carName),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickTile(
            icon: Icons.directions_car_outlined,
            label: 'Arabam.com',
            onTap: () => UrlLauncherService.openExternalUrl(
              context,
              UrlLauncherService.arabamUrl(carName),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickTile(
            icon: Icons.play_circle_outline_rounded,
            iconColor: Colors.redAccent,
            label: 'YouTube Test',
            onTap: () => UrlLauncherService.openExternalUrl(
              context,
              UrlLauncherService.youtubeUrl(carName),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE5EEFF), Color(0xFFD6F7EE)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 26, color: iconColor),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}