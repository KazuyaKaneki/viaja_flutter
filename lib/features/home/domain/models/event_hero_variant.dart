enum EventHeroVariant {
  poster('Sampul Foto'),
  ticket('Tiket Perjalanan'),
  postcard('Kartu Pos');

  final String displayName;

  const EventHeroVariant(this.displayName);
}

enum EventHeroPlacement {
  home,
  hubMisi,
}
