/// The server writes dates with English month names (`05 Dec 2026`).
String serverDateLabel(String date) => date
    .replaceFirst(' May ', ' Mei ')
    .replaceFirst(' Aug ', ' Agu ')
    .replaceFirst(' Oct ', ' Okt ')
    .replaceFirst(' Dec ', ' Des ');

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// A local date in the same shape as [serverDateLabel] (`05 Des 2026`).
String shortDateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${_months[date.month - 1]} '
    '${date.year}';
