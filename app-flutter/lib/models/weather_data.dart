class LiveWeatherData {
  final double temp;
  final double feelsLike;
  final int humidity;
  final int pressure;
  final double? seaLevel;
  final String condition;
  final String description;
  final String icon;
  final double windSpeed;
  final double windDeg;
  final double? windGust;
  final double rain1h;
  final double rain3h;
  final int clouds;
  final String name;
  final String country;
  final double lat;
  final double lon;
  final String source;

  const LiveWeatherData({
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.pressure,
    this.seaLevel,
    required this.condition,
    required this.description,
    required this.icon,
    required this.windSpeed,
    this.windDeg = 0.0,
    this.windGust,
    required this.rain1h,
    required this.rain3h,
    required this.clouds,
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
    this.source = 'OpenWeatherMap',
  });

  /// Converts degrees (0-360) into 16-point compass direction (e.g. N, NNE, SW)
  static String degreesToCompass(double deg) {
    final d = (deg % 360 + 360) % 360;
    const directions = [
      'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
      'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW'
    ];
    final index = ((d + 11.25) / 22.5).floor() % 16;
    return directions[index];
  }

  /// Compass heading string derived from wind direction degrees (e.g. NNE, SSW)
  String get windCompassDirection => degreesToCompass(windDeg);

  factory LiveWeatherData.fromOwmJson(
    Map<String, dynamic> data, {
    String source = 'OpenWeatherMap',
  }) {
    final main = data['main'] as Map<String, dynamic>? ?? {};
    final weatherList = (data['weather'] as List<dynamic>?) ?? [];
    final firstWeather = weatherList.isNotEmpty
        ? (weatherList.first as Map<String, dynamic>)
        : <String, dynamic>{};
    final wind = data['wind'] as Map<String, dynamic>? ?? {};
    final rain = data['rain'] as Map<String, dynamic>? ?? {};
    final cloudsMap = data['clouds'] as Map<String, dynamic>? ?? {};
    final sys = data['sys'] as Map<String, dynamic>? ?? {};
    final coord = data['coord'] as Map<String, dynamic>? ?? {};

    final rawTemp = (main['temp'] as num?)?.toDouble() ?? 0.0;
    final rawFeelsLike = (main['feels_like'] as num?)?.toDouble() ?? 0.0;
    final temp = (rawTemp * 10).roundToDouble() / 10.0;
    final feelsLike = (rawFeelsLike * 10).roundToDouble() / 10.0;
    final rain1h = (rain['1h'] as num?)?.toDouble() ?? 0.0;
    final rain3h = (rain['3h'] as num?)?.toDouble() ?? 0.0;

    final windSpeed = (wind['speed'] as num?)?.toDouble() ?? 0.0;
    final windDeg = (wind['deg'] as num?)?.toDouble() ?? 0.0;
    final windGust = (wind['gust'] as num?)?.toDouble();

    return LiveWeatherData(
      temp: temp,
      feelsLike: feelsLike,
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      pressure: (main['pressure'] as num?)?.toInt() ?? 1013,
      seaLevel: (main['sea_level'] as num?)?.toDouble(),
      condition: firstWeather['main'] as String? ?? 'Clear',
      description: firstWeather['description'] as String? ?? 'clear sky',
      icon: firstWeather['icon'] as String? ?? '01d',
      windSpeed: windSpeed,
      windDeg: windDeg,
      windGust: windGust,
      rain1h: rain1h,
      rain3h: rain3h,
      clouds: (cloudsMap['all'] as num?)?.toInt() ?? 0,
      name: data['name'] as String? ?? '',
      country: sys['country'] as String? ?? 'IN',
      lat: (coord['lat'] as num?)?.toDouble() ?? 0.0,
      lon: (coord['lon'] as num?)?.toDouble() ?? 0.0,
      source: source,
    );
  }

  factory LiveWeatherData.fromOpenMeteoJson(
    Map<String, dynamic> data, {
    double? lat,
    double? lon,
    String? name,
    String? country,
  }) {
    final current = data['current'] as Map<String, dynamic>? ?? data;
    final temp = (current['temperature_2m'] as num?)?.toDouble() ?? 0.0;
    final humidity = (current['relative_humidity_2m'] as num?)?.toInt() ?? 0;
    final precip = (current['precipitation'] as num?)?.toDouble() ?? 0.0;
    final rain = (current['rain'] as num?)?.toDouble() ?? 0.0;
    final showers = (current['showers'] as num?)?.toDouble() ?? 0.0;
    final rain1h = precip > 0 ? precip : (rain + showers);
    final wmoCode = (current['weather_code'] as num?)?.toInt() ?? 0;
    final parsed = _parseWmoCode(wmoCode);

    final windKmH = (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0;
    final windSpeed = (windKmH / 3.6 * 10).roundToDouble() / 10.0;
    final windDeg = (current['wind_direction_10m'] as num?)?.toDouble() ?? 0.0;
    final windGustKmH = (current['wind_gusts_10m'] as num?)?.toDouble();
    final windGust = windGustKmH != null ? (windGustKmH / 3.6 * 10).roundToDouble() / 10.0 : null;

    final clouds = (current['cloud_cover'] as num?)?.toInt() ?? (humidity > 70 ? 75 : 20);
    final pressure = (current['surface_pressure'] as num?)?.toInt() ?? 1013;
    final resolvedLat = (data['latitude'] as num?)?.toDouble() ?? lat ?? 0.0;
    final resolvedLon = (data['longitude'] as num?)?.toDouble() ?? lon ?? 0.0;

    return LiveWeatherData(
      temp: (temp * 10).roundToDouble() / 10.0,
      feelsLike: (temp * 10).roundToDouble() / 10.0,
      humidity: humidity,
      pressure: pressure,
      seaLevel: (data['elevation'] as num?)?.toDouble(),
      condition: parsed.$1,
      description: parsed.$2,
      icon: parsed.$3,
      windSpeed: windSpeed,
      windDeg: windDeg,
      windGust: windGust,
      rain1h: rain1h,
      rain3h: rain1h * 2.5,
      clouds: clouds,
      name: name ?? (data['timezone'] as String? ?? 'Hazard Station'),
      country: country ?? 'IN',
      lat: resolvedLat,
      lon: resolvedLon,
      source: 'Open-Meteo IMD Satellite',
    );
  }

  static (String, String, String) _parseWmoCode(int code) {
    switch (code) {
      case 0:
        return ('Clear', 'clear sky', '01d');
      case 1:
        return ('Mainly Clear', 'mainly clear sky', '02d');
      case 2:
        return ('Partly Cloudy', 'partly cloudy', '03d');
      case 3:
        return ('Overcast', 'overcast clouds', '04d');
      case 45:
      case 48:
        return ('Fog', 'fog / rime fog', '50d');
      case 51:
      case 53:
      case 55:
        return ('Drizzle', 'drizzle precipitation', '09d');
      case 61:
        return ('Rain', 'slight rain', '10d');
      case 63:
        return ('Rain', 'moderate rain', '10d');
      case 65:
        return ('Rain', 'heavy rain', '10d');
      case 71:
      case 73:
      case 75:
        return ('Snow', 'snowfall', '13d');
      case 80:
      case 81:
      case 82:
        return ('Rain Showers', 'rain showers', '09d');
      case 95:
      case 96:
      case 99:
        return ('Thunderstorm', 'thunderstorm with rain', '11d');
      default:
        return ('Cloudy', 'scattered clouds', '03d');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'temp': temp,
      'feelsLike': feelsLike,
      'humidity': humidity,
      'pressure': pressure,
      if (seaLevel != null) 'seaLevel': seaLevel,
      'condition': condition,
      'description': description,
      'icon': icon,
      'windSpeed': windSpeed,
      'windDeg': windDeg,
      if (windGust != null) 'windGust': windGust,
      'rain1h': rain1h,
      'rain3h': rain3h,
      'clouds': clouds,
      'name': name,
      'country': country,
      'lat': lat,
      'lon': lon,
      'source': source,
    };
  }
}
