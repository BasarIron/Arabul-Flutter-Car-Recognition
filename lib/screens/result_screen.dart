import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/quick_links_widget.dart';
import '../models/car_record.dart';
import '../theme/app_theme.dart';

class ResultScreen extends StatefulWidget {
  final CarRecord record;
  final ValueChanged<CarRecord> onToggleLike;

  const ResultScreen({
    super.key,
    required this.record,
    required this.onToggleLike,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  Widget build(BuildContext context) {
    final record = widget.record;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ÜST KATMAN: Fotoğraf + Yüzen Butonlar (Stack)
            Stack(
              children: [
                // 1. Katman (En altta): Tam genişlikte araç fotoğrafı
                Container(
                  height: 340,
                  color: AppColors.background,
                  width: double.infinity,
                  child: Image.file(
                    File(record.imagePath),
                    fit: BoxFit.contain,
                  ),
                ),

                // 2. Katman (Sol üst): Geri Butonu
                Positioned(
                  top: 48,
                  left: 16,
                  child: _CircleGlassButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                ),

                // 3. Katman (Sağ üst): Beğen ve Kaydet Butonları
                Positioned(
                  top: 48,
                  right: 16,
                  child: Row(
                    children: [
                      _CircleGlassButton(
                        icon: record.isLiked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor: record.isLiked ? Colors.red : AppColors.textDark,
                        onTap: () {
                          widget.onToggleLike(record);
                          setState(() {}); // İkon rengini anında yenile
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Sol: Araç Adı | Sağ: Dairesel Güven Halkası
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TAHMİN EDİLEN ARAÇ',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMuted,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                record.gorunenAd,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 26,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Dairesel Güven Halkası
                        SizedBox(
                          width: 74,
                          height: 74,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 74,
                                height: 74,
                                child: CircularProgressIndicator(
                                  value: record.guven.clamp(0.0, 1.0),
                                  strokeWidth: 7,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: AppColors.primarySoft,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                '%${(record.guven * 100).toStringAsFixed(1)}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Hızlı Linkler (Sahibinden, Arabam.com, YouTube Test)
                    QuickLinksWidget(carName: record.gorunenAd),
                    const SizedBox(height: 24),

                    // Diğer Olasılıklar Kutusu (2. ve 3. tahmin)
                    if (record.tahminler.length > 1)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Diğer Olasılıklar',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...record.tahminler.skip(1).map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item.gorunenAd,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    Text(
                                      '%${(item.guven * 100).toStringAsFixed(1)}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fotoğrafın üstünde yüzen yuvarlak yarı saydam beyaz buton.
class _CircleGlassButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _CircleGlassButton({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.textDark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.90),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}