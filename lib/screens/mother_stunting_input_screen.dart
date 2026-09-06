import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../services/api_service.dart';
import 'mother_stunting_results_screen.dart';

class MotherStuntingInputScreen extends StatefulWidget {
  const MotherStuntingInputScreen({super.key});

  @override
  State<MotherStuntingInputScreen> createState() =>
      _MotherStuntingInputScreenState();
}

class _MotherStuntingInputScreenState extends State<MotherStuntingInputScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _lilaController = TextEditingController();
  final _bbNowController = TextEditingController();
  final _bbPraHamilController = TextEditingController();
  final _heightController = TextEditingController();

  // State Variables
  int _selectedHb = 1; // Default: 1 (HB Normal)
  String _birthDate = '';
  bool _isLoadingUser = false;
  Map<String, dynamic>? _userData;
  String? _userLoadError;

  // HB Options Definition
  final List<Map<String, dynamic>> _hbOptions = [
    {
      'value': 1,
      'title': 'HB Normal (> 11 g/dL)',
      'subtitle': 'Kadar hemoglobin normal & sehat untuk ibu hamil',
      'color': const Color(0xFF2E7D32),
      'icon': Icons.check_circle_rounded,
    },
    {
      'value': 2,
      'title': 'Anemia Ringan (10 – 10.9 g/dL)',
      'subtitle': 'Perlu asupan gizi zat besi & suplemen TTD',
      'color': Colors.orange,
      'icon': Icons.info_rounded,
    },
    {
      'value': 3,
      'title': 'Anemia Sedang (8 – 9.9 g/dL)',
      'subtitle': 'Memerlukan pemantauan & konsultasi bidan',
      'color': const Color(0xFFD84315),
      'icon': Icons.warning_rounded,
    },
    {
      'value': 4,
      'title': 'Anemia Berat (< 8 g/dL)',
      'subtitle': 'Risiko tinggi — periksa segera ke Puskesmas/RS',
      'color': AppColors.error,
      'icon': Icons.error_rounded,
    },
    {
      'value': 5,
      'title': 'Belum Cek / Tidak Tahu',
      'subtitle': 'Segera periksa kadar HB di fasilitas kesehatan terdekat',
      'color': AppColors.primary,
      'icon': Icons.help_outline_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    if (ApiService.isGuest) {
      _birthDate = DateTime.now()
          .subtract(const Duration(days: 365 * 25))
          .toIso8601String()
          .split('T')[0];
    } else {
      _loadUserData();
    }
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoadingUser = true;
      _userLoadError = null;
    });

    try {
      final data = await ApiService.getUser();
      if (mounted) {
        setState(() {
          _userData = data;
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _userLoadError = e.toString().replaceFirst('Exception: ', '');
          _isLoadingUser = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _lilaController.dispose();
    _bbNowController.dispose();
    _bbPraHamilController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _submitCekStunting() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final lila = _lilaController.text.trim();

    // Check loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final Map<String, dynamic> response;

      if (ApiService.isGuest) {
        final bbPraHamil = _bbPraHamilController.text.trim();
        final tinggiBadan = _heightController.text.trim();

        if (_birthDate.isEmpty) {
          throw Exception('Harap pilih tanggal lahir Anda');
        }

        response = await ApiService.cekStuntingIbuGuest(
          lila: lila,
          hb: _selectedHb.toString(),
          bbPraHamil: bbPraHamil,
          tinggiBadan: tinggiBadan,
          tglLahir: _birthDate,
        );
      } else {
        final bbNow = _bbNowController.text.trim();

        response = await ApiService.cekStuntingIbu(
          lila: lila,
          hb: _selectedHb.toString(),
          bbNow: bbNow,
        );
      }

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        final dynamic resultsData = response['data'];
        if (resultsData is Map<String, dynamic>) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MotherStuntingResultsScreen(
                results: resultsData,
                motherName: ApiService.isGuest
                    ? 'Ibu'
                    : (_userData?['namaIbu'] ?? 'Ibu'),
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Data berhasil diproses'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Cek Stunting Ibu',
          style: AppTypography.titleLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoadingUser
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card
                      _buildHeaderCard(),
                      const SizedBox(height: 24.0),

                      // Mode Profile Info (Logged-in vs Guest)
                      if (!ApiService.isGuest)
                        _buildUserProfileSummary()
                      else
                        _buildGuestInputs(),

                      const SizedBox(height: 24.0),

                      // Common Inputs (LILA & BB Now for Logged In)
                      if (!ApiService.isGuest) ...[
                        _buildSectionTitle(
                          icon: Icons.scale_rounded,
                          title: 'Berat Badan Saat Ini (kg)',
                        ),
                        const SizedBox(height: 8.0),
                        _buildTextField(
                          controller: _bbNowController,
                          hint: 'Contoh: 58.5',
                          icon: Icons.monitor_weight_outlined,
                          suffix: 'kg',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Harap masukkan berat badan saat ini';
                            }
                            final val = double.tryParse(value);
                            if (val == null || val <= 0) {
                              return 'Masukkan angka berat badan yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24.0),
                      ],

                      // Lingkar Lengan Atas (LILA)
                      _buildSectionTitle(
                        icon: Icons.straighten_rounded,
                        title: 'Lingkar Lengan Atas / LILA (cm)',
                      ),
                      const SizedBox(height: 8.0),
                      _buildTextField(
                        controller: _lilaController,
                        hint: 'Contoh: 24.0',
                        icon: Icons.straighten_rounded,
                        suffix: 'cm',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Harap masukkan nilai LILA';
                          }
                          final val = double.tryParse(value);
                          if (val == null || val <= 0) {
                            return 'Masukkan angka LILA yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8.0),
                      _buildInfoTip(
                        'Lingkar Lengan Atas (LILA) minimal 23.5 cm untuk mencegah risiko Kekurangan Energi Kronis (KEK).',
                      ),
                      const SizedBox(height: 28.0),

                      // Kadar Hemoglobin (HB) Selector
                      _buildSectionTitle(
                        icon: Icons.bloodtype_rounded,
                        title: 'Kadar Hemoglobin (HB)',
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        'Pilih kategori kadar hemoglobin darah Anda saat ini:',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onSurfaceVariant.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14.0),
                      ..._hbOptions.map((opt) => _buildHbOptionCard(opt)),

                      const SizedBox(height: 36.0),

                      // Submit Button
                      ElevatedButton(
                        onPressed: _submitCekStunting,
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
                          'Proses & Analisis Risiko Ibu',
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32.0),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF006565),
            Color(0xFF004D4D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 16.0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: AppColors.onPrimary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: const Icon(
              Icons.pregnant_woman_rounded,
              color: AppColors.onPrimary,
              size: 32.0,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Deteksi Dini Stunting Ibu',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'Kalkulator status gizi & risiko ibu hamil untuk mencegah stunting sejak masa kehamilan.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.85),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfileSummary() {
    final namaIbu = _userData?['namaIbu'] ?? 'Ibu';
    final tb = _userData?['tinggiBadan']?.toString() ?? '-';
    final bbPra = _userData?['bbPraHamil']?.toString() ?? '-';
    final tglLahir = _userData?['tanggalLahir']?.toString() ?? '-';

    final isProfileIncomplete = tb == '-' ||
        tb == '0' ||
        bbPra == '-' ||
        bbPra == '0' ||
        tglLahir == '-' ||
        tglLahir.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18.0),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.onSurface.withValues(alpha: 0.02),
                blurRadius: 10.0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20.0,
                    backgroundColor: AppColors.secondaryFixed,
                    child: Text(
                      namaIbu.isNotEmpty ? namaIbu[0].toUpperCase() : 'I',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.onSecondaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profil Ibu:',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.onSurfaceVariant.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                        Text(
                          namaIbu,
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14.0),
              Divider(
                height: 1.0,
                color: AppColors.outlineVariant.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildProfileMetric('Tinggi Badan', '$tb cm'),
                  _buildProfileMetric('BB Pra-Hamil', '$bbPra kg'),
                  _buildProfileMetric('Tgl Lahir', tglLahir),
                ],
              ),
            ],
          ),
        ),
        if (isProfileIncomplete) ...[
          const SizedBox(height: 12.0),
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                color: Colors.orange.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 20.0,
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'Data TB / BB Pra-Hamil / Tanggal Lahir belum lengkap di profil Anda. Harap lengkapi di menu Profil agar kalkulasi IMT akurat.',
                    style: AppTypography.labelSmall.copyWith(
                      color: const Color(0xFFE65100),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProfileMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
            fontSize: 10.5,
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          value,
          style: AppTypography.bodySmall.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildGuestInputs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Tanggal Lahir
        _buildSectionTitle(
          icon: Icons.cake_outlined,
          title: 'Tanggal Lahir Ibu',
        ),
        const SizedBox(height: 8.0),
        InkWell(
          onTap: () async {
            final initial = DateTime.tryParse(_birthDate) ??
                DateTime.now().subtract(const Duration(days: 365 * 25));
            final picked = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: DateTime.now().subtract(const Duration(days: 365 * 70)),
              lastDate: DateTime.now().subtract(const Duration(days: 365 * 10)),
            );
            if (picked != null) {
              setState(() {
                _birthDate =
                    "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
              });
            }
          },
          borderRadius: BorderRadius.circular(16.0),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18.0,
              vertical: 16.0,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: AppColors.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.primary,
                      size: 20.0,
                    ),
                    const SizedBox(width: 12.0),
                    Text(
                      _birthDate.isNotEmpty
                          ? _birthDate
                          : 'Pilih Tanggal Lahir',
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.arrow_drop_down_rounded,
                  color: AppColors.outline,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20.0),

        // Tinggi Badan
        _buildSectionTitle(
          icon: Icons.height_rounded,
          title: 'Tinggi Badan (cm)',
        ),
        const SizedBox(height: 8.0),
        _buildTextField(
          controller: _heightController,
          hint: 'Contoh: 158.0',
          icon: Icons.height_rounded,
          suffix: 'cm',
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Harap masukkan tinggi badan';
            }
            final val = double.tryParse(value);
            if (val == null || val <= 0) {
              return 'Masukkan angka tinggi badan yang valid';
            }
            return null;
          },
        ),
        const SizedBox(height: 20.0),

        // BB Pra-Hamil
        _buildSectionTitle(
          icon: Icons.monitor_weight_outlined,
          title: 'Berat Badan Sebelum Hamil (kg)',
        ),
        const SizedBox(height: 8.0),
        _buildTextField(
          controller: _bbPraHamilController,
          hint: 'Contoh: 48.0',
          icon: Icons.monitor_weight_outlined,
          suffix: 'kg',
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Harap masukkan berat badan sebelum hamil';
            }
            final val = double.tryParse(value);
            if (val == null || val <= 0) {
              return 'Masukkan angka berat badan yang valid';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18.0),
        const SizedBox(width: 8.0),
        Text(
          title,
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String suffix,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: AppTypography.bodyMedium.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.onSurface,
      ),
      validator: validator,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        hintText: hint,
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
        ),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20.0),
        suffixText: suffix,
        suffixStyle: AppTypography.bodySmall.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18.0,
          vertical: 16.0,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }

  Widget _buildInfoTip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 16.0,
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              text,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.primary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHbOptionCard(Map<String, dynamic> opt) {
    final int value = opt['value'];
    final bool isSelected = _selectedHb == value;
    final Color color = opt['color'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedHb = value;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10.0),
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.06)
              : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: isSelected
                ? color
                : AppColors.outlineVariant.withValues(alpha: 0.3),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.12),
                    blurRadius: 8.0,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.15)
                    : AppColors.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(
                opt['icon'],
                color: isSelected ? color : AppColors.outline,
                size: 20.0,
              ),
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    opt['title'],
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? color : AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    opt['subtitle'],
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Radio<int>(
              value: value,
              groupValue: _selectedHb,
              activeColor: color,
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedHb = val;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
