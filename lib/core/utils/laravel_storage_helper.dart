import 'package:flutter/widgets.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';

class LaravelStorageHelper {
  static const Map<String, String> _staticAssetToStorageMap = {
    'assets/images/search/borobudur_hd.jpg': '/storage/destinations/borobudur-hd.jpg',
    'assets/images/destination_borobudur.png': '/storage/destinations/borobudur.jpg',
    'assets/images/search/ranu_kumbolo_hd.jpg': '/storage/destinations/ranu-kumbolo-hd.jpg',
    'assets/images/search/kawah_ijen_hd.jpg': '/storage/destinations/kawah-ijen-hd.jpg',
    'assets/images/destination_kawah_ijen.png': '/storage/destinations/kawah-ijen.jpg',
    'assets/images/search/pantai_pink_hd.jpg': '/storage/destinations/pantai-pink-hd.jpg',
    'assets/images/destination_pantai_pink.png': '/storage/destinations/pantai-pink.jpg',
    'assets/images/search/coban_rondo_hd.jpg': '/storage/destinations/coban-rondo-hd.jpg',
    'assets/images/search/lawang_sewu_hd.jpg': '/storage/destinations/lawang-sewu-hd.jpg',
    'assets/images/destination_lawang_sewu.png': '/storage/destinations/lawang-sewu.jpg',
    'assets/images/destination_kota_lama.png': '/storage/destinations/kota-lama.jpg',
    'assets/images/destination_curug_lawe.png': '/storage/destinations/curug-lawe.jpg',
    'assets/images/destination_gedong_songo.png': '/storage/destinations/gedong-songo.jpg',
    'assets/images/curuglawe.jpg': '/storage/destinations/curug-lawe.jpg',
    'assets/images/kotatuasemarang.jpg': '/storage/destinations/kota-lama.jpg',
    'assets/images/quest_bukit_rhema.png': '/storage/missions/bukit-rhema.jpg',
    'assets/images/quest_danau_toba.png': '/storage/missions/danau-toba.jpg',
    'assets/images/quest_dieng_kuno.png': '/storage/missions/dieng-kuno.jpg',
    'assets/images/quest_rasa_magelang.png': '/storage/missions/rasa-magelang.jpg',
    'assets/images/quest_sunrise_setumbu.png': '/storage/missions/sunrise-setumbu.jpg',
    'assets/images/quest_tiga_candi.png': '/storage/missions/tiga-candi.jpg',
    'assets/images/thumb_lawang_sewu.png': '/storage/missions/lawang-sewu.jpg',
    'assets/images/feeds/avatar_bahrul.png': '/storage/avatars/bahrul.png',
    'assets/images/feeds/avatar_farel.png': '/storage/avatars/farel.png',
    'assets/images/feeds/avatar_nduy.png': '/storage/avatars/nduy.png',
    'assets/images/feeds/avatar_rakhuy_explorer.png': '/storage/avatars/rakhuy.png',
    'assets/images/feeds/avatar_rudy.png': '/storage/avatars/rudy.png',
    'assets/images/avatar_user.png': '/storage/avatars/user.png',
  };

  static String resolveUrl(String? path) {
    if (path == null) return '';
    final value = path.trim();
    if (value.isEmpty) return '';
    final mapped = _staticAssetToStorageMap[value] ?? value;
    if (mapped.startsWith('http://') || mapped.startsWith('https://')) {
      return resolveServerUrl(mapped, ApiConstants.baseUrl);
    }
    if (mapped.startsWith('/storage/')) {
      return resolveServerUrl(mapped, ApiConstants.baseUrl);
    }
    if (mapped.startsWith('storage/')) {
      return resolveServerUrl('/$mapped', ApiConstants.baseUrl);
    }
    if (mapped.startsWith('destinations/') ||
        mapped.startsWith('missions/') ||
        mapped.startsWith('avatars/') ||
        mapped.startsWith('posts/')) {
      return resolveServerUrl('/storage/$mapped', ApiConstants.baseUrl);
    }
    return mapped;
  }

  static bool isRemoteOrStorage(String? path) {
    if (path == null) return false;
    final value = path.trim();
    if (value.isEmpty) return false;
    return value.startsWith('http://') ||
        value.startsWith('https://') ||
        value.startsWith('/storage/') ||
        value.startsWith('storage/') ||
        value.startsWith('destinations/') ||
        value.startsWith('missions/') ||
        value.startsWith('avatars/') ||
        value.startsWith('posts/') ||
        _staticAssetToStorageMap.containsKey(value);
  }

  static ImageProvider getImageProvider(String? path) {
    final url = resolveUrl(path);
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return NetworkImage(url, webHtmlElementStrategy: WebHtmlElementStrategy.prefer);
    }
    if (url.isNotEmpty && !url.startsWith('/storage/')) {
      return AssetImage(url);
    }
    return const NetworkImage('');
  }
}

