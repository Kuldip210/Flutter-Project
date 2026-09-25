class WeatherResponse {
  final Location location;
  final CurrentWeather currentWather;
  final Forecast? forecast;

  WeatherResponse({
    required this.location,
    required this.currentWather,
    required this.forecast,
  });

  factory WeatherResponse.fromJson(Map<String, dynamic> json) {
    return WeatherResponse(
      location: Location.fromJson(json['location'] ?? {}),
      currentWather: CurrentWeather.fromJson(json['current'] ?? {}),
      forecast: json['forecast'] != null ? Forecast.fromJson(json['forecast']) : null,
    );
  }
}

class Location {
  final String name;
  final String region;
  final String country;

  Location({
    required this.name,
    required this.region,
    required this.country,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      name: json['name']?.toString() ?? 'Agri Field',
      region: json['region']?.toString() ?? 'State',
      country: json['country']?.toString() ?? 'India',
    );
  }
}

class CurrentWeather {
  final double tempC;
  final int humidity;
  final Condition condition;
  final double? windKph;
  final double? feelsLikeC;
  final int? rainChance;
  final double? uvIndex;

  CurrentWeather({
    required this.tempC,
    required this.humidity,
    required this.condition,
    this.windKph,
    this.feelsLikeC,
    this.rainChance,
    this.uvIndex,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      tempC: (json['temp_c'] as num?)?.toDouble() ?? 28.0,
      humidity: (json['humidity'] as num?)?.toInt() ?? 60,
      condition: Condition.fromJson(json['condition'] ?? {}),
      windKph: (json['wind_kph'] as num?)?.toDouble(),
      feelsLikeC: (json['feelslike_c'] as num?)?.toDouble(),
      rainChance: (json['rain_chance'] as num?)?.toInt(),
      uvIndex: (json['uv'] as num?)?.toDouble(),
    );
  }
}

class Condition {
  final String text;
  final String icon;

  Condition({
    required this.text,
    required this.icon,
  });

  factory Condition.fromJson(Map<String, dynamic> json) {
    return Condition(
      text: json['text']?.toString() ?? 'Clear Sky',
      icon: json['icon']?.toString() ?? '//cdn.weatherapi.com/weather/64x64/day/113.png',
    );
  }
}

class Forecast {
  final List<ForecastDay> forecastday;

  Forecast({
    required this.forecastday,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final list = json['forecastday'] as List? ?? [];
    return Forecast(
      forecastday: list.map((e) => ForecastDay.fromJson(e)).toList(),
    );
  }
}

class ForecastDay {
  final String date;
  final Day day;

  ForecastDay({
    required this.date,
    required this.day,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    return ForecastDay(
      date: json['date']?.toString() ?? '',
      day: Day.fromJson(json['day'] ?? {}),
    );
  }
}

class Day {
  final double maxtempC;
  final double mintempC;
  final Condition condition;
  final int? rainChance;

  Day({
    required this.maxtempC,
    required this.mintempC,
    required this.condition,
    this.rainChance,
  });

  factory Day.fromJson(Map<String, dynamic> json) {
    return Day(
      maxtempC: (json['maxtemp_c'] as num?)?.toDouble() ?? 30.0,
      mintempC: (json['mintemp_c'] as num?)?.toDouble() ?? 22.0,
      condition: Condition.fromJson(json['condition'] ?? {}),
      rainChance: (json['rain_chance'] as num?)?.toInt(),
    );
  }
}