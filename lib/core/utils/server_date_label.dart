/// The server writes dates with English month names (`05 Dec 2026`).
String serverDateLabel(String date) => date
    .replaceFirst(' May ', ' Mei ')
    .replaceFirst(' Aug ', ' Agu ')
    .replaceFirst(' Oct ', ' Okt ')
    .replaceFirst(' Dec ', ' Des ');
