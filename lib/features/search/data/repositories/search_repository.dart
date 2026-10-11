import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';

class SearchRepository {
  final List<DestinationReview> _reviews = [
    const DestinationReview(
      destinationId: 'borobudur',
      author: 'Nadia Putri',
      avatarPath: 'assets/images/avatar_nduy.png',
      dateLabel: '2 hari lalu',
      rating: 5,
      message:
          'Tempatnya luar biasa indah dan bersejarah. Datang pagi supaya suasananya lebih tenang dan bisa menikmati matahari terbit.',
      photos: ['assets/images/foto_gallery_1.png'],
    ),
    const DestinationReview(
      destinationId: 'borobudur',
      author: 'Rizky Farel',
      avatarPath: 'assets/images/avatar_farel.png',
      dateLabel: '1 minggu lalu',
      rating: 5,
      message:
          'Pemandu lokalnya ramah, area candi bersih, dan informasinya lengkap. Pengalaman yang berkesan bersama keluarga.',
    ),
    const DestinationReview(
      destinationId: 'borobudur',
      author: 'Bahrul Explorer',
      avatarPath: 'assets/images/avatar_bahrul.png',
      dateLabel: '2 minggu lalu',
      rating: 4,
      message:
          'Pemandangannya bagus sekali. Sebaiknya memakai alas kaki yang nyaman karena banyak anak tangga.',
    ),
    const DestinationReview(
      destinationId: 'ijen',
      author: 'Farel Ramadhan',
      avatarPath: 'assets/images/avatar_farel.png',
      dateLabel: '3 hari lalu',
      rating: 5,
      message:
          'Blue fire-nya keren banget. Persiapkan jaket dan stamina untuk pendakian malam.',
    ),
    const DestinationReview(
      destinationId: 'pink-beach',
      author: 'Rakhuy Explorer',
      avatarPath: 'assets/images/avatar_rakhuy_explorer.png',
      dateLabel: '5 hari lalu',
      rating: 5,
      message:
          'Airnya jernih dan pasirnya unik. Jangan lupa membawa perlengkapan snorkeling sendiri.',
    ),
  ];

  final List<Destination> _destinations = const [
    Destination(
      id: 'ranu-kumbolo',
      name: 'Ranu Kumbolo / Gunung Semeru',
      location: 'Taman Nasional Bromo Tengger Semeru',
      description:
          'Danau air tawar eksotis berketinggian 2.400 mdpl di jalur pendakian Gunung Semeru yang terkenal dengan panorama matahari terbitnya.',
      about:
          'Ranu Kumbolo adalah danau alami di jalur pendakian Gunung Semeru. Dikelilingi perbukitan hijau, tempat ini menjadi lokasi istirahat favorit pendaki dan dikenal dengan panorama matahari terbitnya.',
      rating: 4.9,
      reviewCount: 120,
      distanceKm: 12.4,
      imagePath: 'assets/images/search/ranu_kumbolo_hd.jpg',
      category: 'Alam',
      tags: ['Level Sedang', 'Camping Ground'],
      xpReward: 250,
      coordinates: '8°01\'38"S 112°55\'23"E',
      trekDuration: '~4.5 Jam Trek',
      adventureCategory: 'Gunung & Alam',
      difficulty: 'Sedang',
      ticketPriceValue: 19000,
      openingHours: 'Setiap hari, 06.00–17.00',
      ticketPrice: 'Mulai Rp 19.000',
      facilities: ['Area istirahat', 'Toilet', 'Pos pendakian'],
    ),
    Destination(
      id: 'ijen',
      name: 'Kawah Ijen & Blue Fire',
      location: 'Banyuwangi, Jawa Timur',
      description:
          'Saksikan fenomena api biru dan danau kawah berwarna toska dari puncak Ijen.',
      about:
          'Kawah Ijen terkenal dengan fenomena blue fire yang langka dan danau kawah berwarna biru kehijauan. Pendakian malam memberi kesempatan untuk melihat api biru sebelum matahari terbit.',
      rating: 4.8,
      reviewCount: 945,
      distanceKm: 8.4,
      imagePath: 'assets/images/search/kawah_ijen_hd.jpg',
      category: 'Alam',
      tags: ['Pendakian', 'Blue Fire', 'Populer'],
      xpReward: 300,
      coordinates: '8°03\'30"S 114°14\'30"E',
      trekDuration: '~2.5 Jam Trek',
      adventureCategory: 'Gunung & Alam',
      difficulty: 'Sulit',
      ticketPriceValue: 5000,
      openingHours: 'Setiap hari, 01.00–12.00',
      ticketPrice: 'Mulai Rp 5.000',
      facilities: ['Pos pendakian', 'Pemandu lokal', 'Parkir'],
    ),
    Destination(
      id: 'borobudur',
      name: 'Candi Borobudur',
      location: 'Magelang, Jawa Tengah',
      description:
          'Jelajahi warisan dunia dengan relief bersejarah dan pemandangan perbukitan.',
      about:
          'Candi Borobudur merupakan warisan budaya dunia dengan ribuan relief dan stupa. Nikmati tur sejarah, matahari terbit, serta pemandangan perbukitan Menoreh dari area candi.',
      rating: 4.9,
      reviewCount: 1200,
      distanceKm: 12.5,
      imagePath: 'assets/images/search/borobudur_hd.jpg',
      category: 'Budaya',
      tags: ['Warisan Dunia', 'Sejarah', 'Favorit'],
      xpReward: 250,
      coordinates: '7°36\'28"S 110°12\'13"E',
      trekDuration: '~1 Jam Jelajah',
      adventureCategory: 'Wisata Budaya',
      difficulty: 'Santai',
      ticketPriceValue: 50000,
      openingHours: 'Setiap hari, 06.30–16.30',
      ticketPrice: 'Mulai Rp 50.000',
      facilities: ['Pemandu wisata', 'Museum', 'Area parkir'],
    ),
    Destination(
      id: 'pink-beach',
      name: 'Pantai Pink & Pulau Komodo',
      location: 'Manggarai Barat, Nusa Tenggara Timur',
      description:
          'Nikmati pantai berpasir merah muda dan jelajahi keindahan laut Komodo.',
      about:
          'Pantai Pink memiliki warna pasir khas yang berasal dari campuran pasir putih dan organisme laut merah. Lokasinya berada di kawasan Taman Nasional Komodo dengan air jernih dan terumbu karang.',
      rating: 4.8,
      reviewCount: 876,
      distanceKm: 18.7,
      imagePath: 'assets/images/search/pantai_pink_hd.jpg',
      category: 'Pantai',
      tags: ['Snorkeling', 'Pulau', 'Favorit'],
      xpReward: 300,
      coordinates: '8°37\'55"S 119°33\'09"E',
      trekDuration: '~30 mnt Jelajah',
      adventureCategory: 'Bahari & Pantai',
      difficulty: 'Santai',
      ticketPriceValue: 25000,
      openingHours: 'Setiap hari, 07.00–17.00',
      ticketPrice: 'Mulai Rp 25.000',
      facilities: ['Dermaga', 'Pemandu lokal', 'Area snorkeling'],
    ),
    Destination(
      id: 'coban-rondo',
      name: 'Coban Rondo Trekking',
      location: 'Malang, Jawa Timur',
      description:
          'Susuri jalur hijau menuju air terjun dan udara sejuk di kawasan Pujon.',
      about:
          'Coban Rondo menawarkan air terjun dengan akses trekking yang dikelilingi hutan pinus. Tersedia beberapa jalur jalan kaki untuk pengunjung dengan tingkat pengalaman berbeda.',
      rating: 4.7,
      reviewCount: 530,
      distanceKm: 22.1,
      imagePath: 'assets/images/search/coban_rondo_hd.jpg',
      category: 'Alam',
      tags: ['Trekking', 'Air Terjun', 'Keluarga'],
      xpReward: 200,
      coordinates: '7°53\'21"S 112°28\'13"E',
      trekDuration: '~45 mnt Trek',
      adventureCategory: 'Gunung & Alam',
      difficulty: 'Santai',
      ticketPriceValue: 15000,
      openingHours: 'Setiap hari, 08.00–16.00',
      ticketPrice: 'Mulai Rp 15.000',
      facilities: ['Toilet', 'Area piknik', 'Parkir'],
    ),
    Destination(
      id: 'lawang-sewu',
      name: 'Lawang Sewu',
      location: 'Semarang, Jawa Tengah',
      description:
          'Kenali sejarah perkeretaapian Indonesia di bangunan ikonik Semarang.',
      about:
          'Lawang Sewu adalah bangunan bersejarah peninggalan perusahaan kereta api Hindia Belanda. Arsitektur kolonial dan cerita sejarahnya menjadikannya salah satu ikon Kota Semarang.',
      rating: 4.8,
      reviewCount: 693,
      distanceKm: 2.4,
      imagePath: 'assets/images/search/lawang_sewu_hd.jpg',
      category: 'Budaya',
      tags: ['Sejarah', 'Kota', 'Arsitektur'],
      xpReward: 150,
      coordinates: '6°59\'05"S 110°24\'39"E',
      trekDuration: '~1 Jam Jelajah',
      adventureCategory: 'Wisata Budaya',
      difficulty: 'Santai',
      ticketPriceValue: 10000,
      openingHours: 'Setiap hari, 08.00–20.00',
      ticketPrice: 'Mulai Rp 10.000',
      facilities: ['Museum', 'Pemandu wisata', 'Parkir'],
    ),
  ];

  List<Destination> getDestinations() => List.unmodifiable(_destinations);

  List<DestinationReview> getReviews() => List.unmodifiable(_reviews);

  Destination? findDestination(String id) {
    for (final destination in _destinations) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  void addReview(DestinationReview review) {
    _reviews.insert(0, review);
  }

  List<String> getPopularKeywords() => const [
        'Borobudur',
        'Pantai Kuta',
        'Bromo Sunrise',
        'Labuan Bajo',
      ];
}
