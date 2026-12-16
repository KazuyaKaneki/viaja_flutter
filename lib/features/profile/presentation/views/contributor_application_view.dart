import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/data/repositories/contributor_application_repository.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_application.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

class ContributorApplicationView extends ConsumerStatefulWidget {
  final String initialName;
  final String initialLocation;

  const ContributorApplicationView({
    super.key,
    this.initialName = '',
    this.initialLocation = '',
  });

  @override
  ConsumerState<ContributorApplicationView> createState() =>
      _ContributorApplicationViewState();
}

class _ContributorApplicationViewState
    extends ConsumerState<ContributorApplicationView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _location;
  DateTime? _birthDate;
  LatLng? _point;
  ContributorApplication? _application;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _birthDateError;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _location = TextEditingController(text: widget.initialLocation);
    _loadApplication();
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _loadApplication() async {
    try {
      final application = await ref
          .read(contributorApplicationRepositoryProvider)
          .fetch();
      if (!mounted) return;
      setState(() {
        _application = application;
        _isLoading = false;
        if (application != null && application.status == 'rejected') {
          _name.text = application.name;
          _location.text = application.location;
          _birthDate = DateTime.tryParse(application.birthDate);
          _point = LatLng(application.latitude, application.longitude);
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _errorOf(error);
      });
    }
  }

  String _errorOf(Object error) => error is ApiException
      ? error.message
      : 'Tidak dapat memuat permintaan. Periksa koneksi lalu coba lagi.';

  Future<void> _chooseBirthDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final value = await showDatePicker(
      context: context,
      initialDate:
          _birthDate ?? DateTime(today.year - 20, today.month, today.day),
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: 'Pilih tanggal lahir',
    );
    if (!mounted) return;
    if (value != null) {
      setState(() {
        _birthDate = value;
        _birthDateError = null;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_birthDate == null) {
      setState(() => _birthDateError = 'Tanggal lahir wajib dipilih.');
      return;
    }
    final point = _point;
    if (point == null) {
      setState(() => _errorMessage = 'Pilih titik lokasi pada peta.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final application = await ref
          .read(contributorApplicationRepositoryProvider)
          .submit({
            'name': _name.text.trim(),
            'birth_date': _dateForApi(_birthDate!),
            'location': _location.text.trim(),
            'latitude': point.latitude,
            'longitude': point.longitude,
          });
      if (!mounted) return;
      setState(() {
        _application = application;
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permintaan kontributor berhasil dikirim.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = _errorOf(error);
      });
    }
  }

  String _dateForApi(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _dateLabel(DateTime? date) {
    if (date == null) return 'Pilih tanggal lahir';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  bool get _hasActiveApplication =>
      _application?.status == 'pending' || _application?.status == 'approved';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        title: Text(
          'Ajukan sebagai Kontributor',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ResponsiveCenter(
              maxWidth: 720,
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveLayout.horizontalPadding(context),
                  vertical: 20,
                ),
                children: [
                  if (_application != null)
                    _statusCard(_application!)
                  else
                    _introCard(),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    _errorCard(_errorMessage!),
                  ],
                  if (!_hasActiveApplication) ...[
                    const SizedBox(height: 16),
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _label('Nama lengkap'),
                          TextFormField(
                            key: const ValueKey('contributor-application-name'),
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            decoration: _decoration('Masukkan nama lengkap'),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Nama lengkap wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          _label('Tanggal lahir'),
                          OutlinedButton.icon(
                            key: const ValueKey(
                              'contributor-application-birth-date',
                            ),
                            onPressed: _chooseBirthDate,
                            icon: const Icon(Icons.calendar_month_rounded),
                            label: Text(_dateLabel(_birthDate)),
                            style: OutlinedButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              minimumSize: const Size.fromHeight(52),
                              foregroundColor: context.textPrimary,
                              side: BorderSide(
                                color: context.borderColor,
                              ),
                            ),
                          ),
                          if (_birthDateError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6, left: 12),
                              child: Text(
                                _birthDateError!,
                                style: GoogleFonts.poppins(
                                  color: AppColors.badgeRed,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          _label('Lokasi / alamat'),
                          TextFormField(
                            key: const ValueKey(
                              'contributor-application-location',
                            ),
                            controller: _location,
                            textCapitalization: TextCapitalization.words,
                            decoration: _decoration(
                              'Kota atau alamat domisili',
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Lokasi wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          _label('Titik lokasi'),
                          Text(
                            'Pilih lokasi kamu pada peta. Koordinat akan terisi otomatis.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: context.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ContributorLocationPicker(
                            key: const ValueKey('contributor-application-map'),
                            selected: _point,
                            title: 'Pilih lokasi domisili',
                            onPicked: (point) => setState(() => _point = point),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _coordinate(
                                  'Latitude',
                                  _point?.latitude,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _coordinate(
                                  'Longitude',
                                  _point?.longitude,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            key: const ValueKey(
                              'contributor-application-submit',
                            ),
                            onPressed: _isSubmitting ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.brandBlue,
                              minimumSize: const Size.fromHeight(50),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'Kirim Permintaan',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _introCard() => _card(
    icon: Icons.volunteer_activism_rounded,
    title: 'Bagikan pengetahuan lokal kamu',
    body: 'Lengkapi data berikut untuk meminta akses sebagai kontributor. Admin akan meninjau permintaan kamu.',
    color: AppColors.brandBlue,
  );

  Widget _statusCard(ContributorApplication application) {
    final approved = application.status == 'approved';
    final pending = application.status == 'pending';
    return _card(
      icon: approved
          ? Icons.verified_rounded
          : pending
          ? Icons.hourglass_top_rounded
          : Icons.cancel_rounded,
      title: approved
          ? 'Permintaan disetujui'
          : pending
          ? 'Menunggu persetujuan'
          : 'Permintaan ditolak',
      body: approved
          ? 'Akun kamu telah mendapatkan akses kontributor.'
          : pending
          ? 'Admin sedang meninjau data yang kamu kirim.'
          : application.reviewNotes ??
                'Kamu dapat memperbarui data dan mengirim ulang permintaan.',
      color: approved
          ? AppColors.statMintIcon
          : pending
          ? AppColors.brandBlue
          : AppColors.badgeRed,
    );
  }

  Widget _card({
    required IconData icon,
    required String title,
    required String body,
    required Color color,
  }) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: context.dividerColor),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  color: context.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: GoogleFonts.poppins(
                  color: context.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _errorCard(String message) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.isDarkMode
          ? AppColors.badgeRed.withValues(alpha: 0.16)
          : AppColors.socialPinkPastel,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      message,
      style: GoogleFonts.poppins(color: AppColors.badgeRed, fontSize: 12),
    ),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: context.textPrimary,
      ),
    ),
  );

  Widget _coordinate(String label, double? value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      Container(
        key: ValueKey('contributor-application-${label.toLowerCase()}'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.borderColor),
        ),
        child: Text(
          value?.toStringAsFixed(6) ?? 'Belum dipilih',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: context.textSecondary,
          ),
        ),
      ),
    ],
  );

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: context.cardBg,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: context.borderColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: context.borderColor),
    ),
  );
}
