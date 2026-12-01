import 'package:viaja_app/core/data/destination_catalog.dart';

/// Bundled fallback banner photos for every catalog and seeded server destination.
class DestinationPhotoAssets {
  DestinationPhotoAssets._();

  static const String _base = 'assets/images/destinations/';

  static const Map<String, String> byCatalogId = {
    DestinationCatalog.candiBorobudurId: '${_base}candi_borobudur.jpg',
    DestinationCatalog.candiPawonId: '${_base}candi_pawon.jpg',
    DestinationCatalog.svargabumiBorobudurId: '${_base}svargabumi_borobudur.jpg',
    DestinationCatalog.bukitDagiId: '${_base}bukit_dagi.jpg',
    DestinationCatalog.desaWisataCandirejoId: '${_base}desa_wisata_candirejo.jpg',
    DestinationCatalog.candiMendutId: '${_base}candi_mendut.jpg',
    DestinationCatalog.punthukSetumbuId: '${_base}punthuk_setumbu.jpg',
    DestinationCatalog.bukitRhemaId: '${_base}bukit_rhema.jpg',
    DestinationCatalog.ranuKumboloId: '${_base}ranu_kumbolo.jpg',
    DestinationCatalog.kawahIjenId: '${_base}kawah_ijen.jpg',
    DestinationCatalog.pantaiPinkId: '${_base}pantai_pink.jpg',
    DestinationCatalog.cobanRondoId: '${_base}coban_rondo.jpg',
    DestinationCatalog.lawangSewuId: '${_base}lawang_sewu.jpg',
    DestinationCatalog.kotaLamaSemarangId: '${_base}kota_lama_semarang.jpg',
    DestinationCatalog.curugLaweBenowoId: '${_base}curug_lawe_benowo.jpg',
    DestinationCatalog.candiGedongSongoId: '${_base}candi_gedong_songo.jpg',
  };

  static const List<(String keyword, String file)> _nameKeywords = [
    ('borobudur', 'candi_borobudur.jpg'),
    ('pawon', 'candi_pawon.jpg'),
    ('svargabumi', 'svargabumi_borobudur.jpg'),
    ('bukit dagi', 'bukit_dagi.jpg'),
    ('candirejo', 'desa_wisata_candirejo.jpg'),
    ('mendut', 'candi_mendut.jpg'),
    ('setumbu', 'punthuk_setumbu.jpg'),
    ('rhema', 'bukit_rhema.jpg'),
    ('gereja ayam', 'bukit_rhema.jpg'),
    ('ranu kumbolo', 'ranu_kumbolo.jpg'),
    ('semeru', 'ranu_kumbolo.jpg'),
    ('kawah ijen', 'kawah_ijen.jpg'),
    ('ijen', 'kawah_ijen.jpg'),
    ('pantai pink', 'pantai_pink.jpg'),
    ('pink beach', 'pantai_pink.jpg'),
    ('coban rondo', 'coban_rondo.jpg'),
    ('lawang sewu', 'lawang_sewu.jpg'),
    ('kota lama', 'kota_lama_semarang.jpg'),
    ('curug lawe', 'curug_lawe_benowo.jpg'),
    ('benowo', 'curug_lawe_benowo.jpg'),
    ('gedong songo', 'candi_gedong_songo.jpg'),
    ('andong', 'gunung_andong.jpg'),
    ('prambanan', 'candi_prambanan.jpg'),
    ('rinjani', 'gunung_rinjani.jpg'),
    ('segara anak', 'gunung_rinjani.jpg'),
    ('raja ampat', 'raja_ampat.jpg'),
    ('wayag', 'raja_ampat.jpg'),
    ('komodo', 'taman_nasional_komodo.jpg'),
    ('danau toba', 'danau_toba.jpg'),
    ('samosir', 'danau_toba.jpg'),
    ('bunaken', 'taman_nasional_bunaken.jpg'),
    ('toraja', 'tana_toraja.jpg'),
    ('kete kesu', 'tana_toraja.jpg'),
    ('wakatobi', 'wakatobi.jpg'),
    ('derawan', 'kepulauan_derawan.jpg'),
    ('kakaban', 'kepulauan_derawan.jpg'),
    ('tanjung tinggi', 'pantai_tanjung_tinggi.jpg'),
    ('belitung', 'pantai_tanjung_tinggi.jpg'),
    ('dieng', 'dieng_telaga_warna.jpg'),
    ('telaga warna', 'dieng_telaga_warna.jpg'),
    ('nusa penida', 'nusa_penida.jpg'),
    ('kelingking', 'nusa_penida.jpg'),
  ];

  /// Returns the bundled asset path matching [id], [slug], or [name], or null.
  static String? fallbackFor({String? id, String? slug, String? name}) {
    if (id != null && byCatalogId.containsKey(id)) {
      return byCatalogId[id];
    }
    final normalizedSlug = slug?.trim().toLowerCase();
    if (normalizedSlug != null && byCatalogId.containsKey(normalizedSlug)) {
      return byCatalogId[normalizedSlug];
    }
    final haystack = '${normalizedSlug ?? ''} ${name ?? ''}'.toLowerCase();
    if (haystack.trim().isEmpty) return null;
    for (final (keyword, file) in _nameKeywords) {
      if (haystack.contains(keyword)) return '$_base$file';
    }
    return null;
  }

  /// True for legacy mission paths that are not hosted publicly on the server.
  static bool isBrokenLegacyStorage(String? path) {
    final value = path?.trim().toLowerCase() ?? '';
    return value.contains('/storage/missions/') ||
        value.startsWith('storage/missions/') ||
        value.startsWith('missions/');
  }

  /// Resolves the best usable cover image path, falling back to a bundled photo
  /// whenever [remoteUrl] is empty or points to an unhosted legacy path.
  static String resolveCover({
    String? remoteUrl,
    String? existingPath,
    String? id,
    String? slug,
    String? name,
  }) {
    final trimmedRemote = remoteUrl?.trim() ?? '';
    if (trimmedRemote.isNotEmpty && !isBrokenLegacyStorage(trimmedRemote)) {
      return trimmedRemote;
    }
    final fallback = fallbackFor(id: id, slug: slug, name: name);
    if (fallback != null) return fallback;
    final trimmedExisting = existingPath?.trim() ?? '';
    if (trimmedExisting.isNotEmpty &&
        !isBrokenLegacyStorage(trimmedExisting)) {
      return trimmedExisting;
    }
    return '';
  }
}
