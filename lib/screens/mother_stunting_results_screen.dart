import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class MotherStuntingResultsScreen extends StatelessWidget {
  final Map<String, dynamic> results;
  final String motherName;

  const MotherStuntingResultsScreen({
    super.key,
    required this.results,
    this.motherName = 'Ibu',
  });

  @override
  Widget build(BuildContext context) {
    final String lilaText = results['lila']?.toString() ?? 'Data LILA tidak tersedia';
    final String hbText = results['hb']?.toString() ?? 'Data HB tidak tersedia';
    final String imtText = results['IMT']?.toString() ?? 'Data IMT tidak tersedia';
    final String usiaText = results['usia']?.toString() ?? 'Data Usia tidak tersedia';

    final String lowerLila = lilaText.toLowerCase();
    final String lowerHb = hbText.toLowerCase();
    final String lowerImt = imtText.toLowerCase();
    final String lowerUsia = usiaText.toLowerCase();

    // 1. Evaluasi LILA
    final bool isLilaRisk = lowerLila.contains('terlalu rendah') || lowerLila.contains('rendah');
    final String lilaBadgeText = isLilaRisk ? 'Beresiko KEK (< 23.5 cm)' : 'Normal (≥ 23.5 cm)';
    final Color lilaBadgeColor = isLilaRisk ? AppColors.error : const Color(0xFF2E7D32);

    // 2. Evaluasi HB (Perhatikan urutan: cek anemia berat/sedang/ringan terlebih dahulu)
    final String hbBadgeText;
    final Color hbBadgeColor;
    final bool isHbSevereRisk = lowerHb.contains('anemia berat') || lowerHb.contains('anemia sedang');
    final bool isHbMildRisk = lowerHb.contains('anemia ringan') || lowerHb.contains('segera cek');

    if (lowerHb.contains('anemia berat')) {
      hbBadgeText = 'Anemia Berat (< 8 g/dL)';
      hbBadgeColor = AppColors.error;
    } else if (lowerHb.contains('anemia sedang')) {
      hbBadgeText = 'Anemia Sedang (8–9.9 g/dL)';
      hbBadgeColor = const Color(0xFFD84315);
    } else if (lowerHb.contains('anemia ringan')) {
      hbBadgeText = 'Anemia Ringan (10–10.9 g/dL)';
      hbBadgeColor = Colors.orange;
    } else if (lowerHb.contains('segera cek') || lowerHb.contains('belum')) {
      hbBadgeText = 'Belum Diperiksa';
      hbBadgeColor = AppColors.primary;
    } else {
      hbBadgeText = 'HB Normal (> 11 g/dL)';
      hbBadgeColor = const Color(0xFF2E7D32);
    }

    // 3. Evaluasi IMT & Rekomendasi Kenaikan BB
    final String imtBadgeText;
    final Color imtBadgeColor;
    final bool isImtRisk;
    if (lowerImt.contains('tidak boleh kosong') || lowerImt.contains('belum diisi')) {
      imtBadgeText = 'Data Belum Lengkap';
      imtBadgeColor = Colors.orange;
      isImtRisk = false;
    } else if (lowerImt.contains('12.5 - 18') || lowerImt.contains('12.5-18')) {
      imtBadgeText = 'IMT Kurang (< 18.5)';
      imtBadgeColor = Colors.orange;
      isImtRisk = true;
    } else if (lowerImt.contains('11.5 - 16') || lowerImt.contains('11.5-16')) {
      imtBadgeText = 'IMT Normal (18.5–24.9)';
      imtBadgeColor = const Color(0xFF2E7D32);
      isImtRisk = false;
    } else if (lowerImt.contains('7 - 11.5') || lowerImt.contains('7-11.5')) {
      imtBadgeText = 'IMT Berlebih (25–29.9)';
      imtBadgeColor = Colors.orange;
      isImtRisk = false;
    } else if (lowerImt.contains('5 - 9') || lowerImt.contains('5-9')) {
      imtBadgeText = 'Obesitas (≥ 30)';
      imtBadgeColor = AppColors.error;
      isImtRisk = true;
    } else {
      imtBadgeText = 'Pedoman Kenaikan BB';
      imtBadgeColor = AppColors.primary;
      isImtRisk = false;
    }

    // 4. Evaluasi Usia Ibu
    final bool isUsiaIncomplete = lowerUsia.contains('belum diisi') || lowerUsia.contains('tidak diisi');
    final bool isUsiaRisk = lowerUsia.contains('kurang dari 19') ||
        lowerUsia.contains('lebih dari 35') ||
        lowerUsia.contains('beresiko');
    final String usiaBadgeText;
    final Color usiaBadgeColor;
    if (isUsiaIncomplete) {
      usiaBadgeText = 'Data Belum Lengkap';
      usiaBadgeColor = Colors.orange;
    } else if (isUsiaRisk) {
      usiaBadgeText = 'Perlu Pengawasan (< 19 / > 35 th)';
      usiaBadgeColor = AppColors.error;
    } else {
      usiaBadgeText = 'Usia Ideal (20–35 th)';
      usiaBadgeColor = const Color(0xFF2E7D32);
    }

    // Evaluasi Keseluruhan Status
    final bool hasHighRisk = isLilaRisk || isHbSevereRisk || isUsiaRisk;
    final bool hasMildRisk = isHbMildRisk || isImtRisk;

    final String overallStatusLabel;
    final String overallStatusDesc;
    final Color statusColor;
    final IconData statusIcon;

    if (hasHighRisk) {
      overallStatusLabel = 'Perlu Perhatian Khusus';
      overallStatusDesc =
          'Ditemukan indikator risiko yang membutuhkan pemantauan dan intervensi gizi segera bersama tenaga kesehatan/bidan.';
      statusColor = AppColors.error;
      statusIcon = Icons.warning_amber_rounded;
    } else if (hasMildRisk) {
      overallStatusLabel = 'Waspada & Tingkatkan Nutrisi';
      overallStatusDesc =
          'Kondisi umum cukup baik, namun disarankan untuk meningkatkan asupan zat besi dan nutrisi harian.';
      statusColor = Colors.orange;
      statusIcon = Icons.info_outline_rounded;
    } else {
      overallStatusLabel = 'Kondisi Ibu Baik & Ideal';
      overallStatusDesc =
          'Indikator kesehatan Anda berada pada batas yang baik. Pertahankan pola makan bergizi dan istirahat yang cukup.';
      statusColor = const Color(0xFF2E7D32);
      statusIcon = Icons.check_circle_outline_rounded;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Hasil Cek Stunting Ibu',
          style: AppTypography.titleLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          children: [
            // Hero Status Card
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    statusColor,
                    statusColor.withValues(alpha: 0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24.0),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: 0.25),
                    blurRadius: 24.0,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: AppColors.onPrimary.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      statusIcon,
                      color: AppColors.onPrimary,
                      size: 44.0,
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Text(
                    overallStatusLabel,
                    style: AppTypography.headlineMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    overallStatusDesc,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.onPrimary.withValues(alpha: 0.92),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28.0),

            // Section Header
            Row(
              children: [
                const Icon(
                  Icons.analytics_outlined,
                  color: AppColors.primary,
                  size: 22.0,
                ),
                const SizedBox(width: 8.0),
                Text(
                  'Rincian 4 Indikator Kesehatan',
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),

            // 1. LILA Indicator Card
            _buildIndicatorCard(
              icon: Icons.straighten_rounded,
              title: 'Lingkar Lengan Atas (LILA)',
              subtitle: 'Indikator Risiko Kurang Energi Kronis (KEK)',
              badgeText: lilaBadgeText,
              badgeColor: lilaBadgeColor,
              content: lilaText,
            ),
            const SizedBox(height: 12.0),

            // 2. HB Indicator Card
            _buildIndicatorCard(
              icon: Icons.water_drop_rounded,
              title: 'Kadar Hemoglobin (HB)',
              subtitle: 'Indikator Anemia Kehamilan',
              badgeText: hbBadgeText,
              badgeColor: hbBadgeColor,
              content: hbText,
            ),
            const SizedBox(height: 12.0),

            // 3. IMT & Rekomendasi BB Card
            _buildIndicatorCard(
              icon: Icons.monitor_weight_outlined,
              title: 'IMT & Target Kenaikan BB',
              subtitle: 'Indeks Massa Tubuh Pra-Hamil',
              badgeText: imtBadgeText,
              badgeColor: imtBadgeColor,
              content: imtText,
            ),
            const SizedBox(height: 12.0),

            // 4. Usia Ibu Card
            _buildIndicatorCard(
              icon: Icons.cake_outlined,
              title: 'Usia Reproduksi Ibu',
              subtitle: 'Kesiapan & Rentang Usia Kehamilan',
              badgeText: usiaBadgeText,
              badgeColor: usiaBadgeColor,
              content: usiaText,
            ),
            const SizedBox(height: 28.0),

            // Actionable Recommendations Card
            Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.onSurface.withValues(alpha: 0.03),
                    blurRadius: 16.0,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.health_and_safety_rounded,
                          color: AppColors.primary,
                          size: 24.0,
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Text(
                          'Rekomendasi Pencegahan Stunting',
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                  _buildTipItem(
                    icon: Icons.medication_rounded,
                    title: 'Tablet Tambah Darah (TTD)',
                    description:
                        'Konsumsi minimal 90 butir TTD selama kehamilan untuk mencegah anemia pada ibu dan janin.',
                  ),
                  const SizedBox(height: 12.0),
                  _buildTipItem(
                    icon: Icons.egg_rounded,
                    title: 'Penuhi Protein Hewani & Asam Folat',
                    description:
                        'Perbanyak konsumsi telur, ikan, daging, hati ayam, dan sayuran hijau setiap hari.',
                  ),
                  const SizedBox(height: 12.0),
                  _buildTipItem(
                    icon: Icons.local_hospital_rounded,
                    title: 'Pemeriksaan Rutin (ANC)',
                    description:
                        'Lakukan periksa kehamilan minimal 6 kali ke Puskesmas atau Bidan terdekat.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32.0),

            // Action Buttons
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 18.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                elevation: 0,
              ),
              child: Text(
                'Selesai & Kembali',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: 24.0),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicatorCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeColor,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.02),
            blurRadius: 12.0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22.0),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      subtitle,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Text(
              badgeText,
              style: AppTypography.labelSmall.copyWith(
                color: badgeColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10.0),
          Text(
            content,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 20.0),
        const SizedBox(width: 10.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.8),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
