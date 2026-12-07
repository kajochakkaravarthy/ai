enum RegionZone {
  westernHimalayas('Western Himalayas'),
  northEast('North-East'),
  westernGhats('Western Ghats'),
  easternGhats('Eastern Ghats');

  const RegionZone(this.label);
  final String label;

  static RegionZone fromString(String value) {
    switch (value) {
      case 'Western Himalayas':
        return RegionZone.westernHimalayas;
      case 'North-East':
        return RegionZone.northEast;
      case 'Western Ghats':
        return RegionZone.westernGhats;
      case 'Eastern Ghats':
        return RegionZone.easternGhats;
      default:
        return RegionZone.westernHimalayas;
    }
  }

  String toJson() => label;
}
