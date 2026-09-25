abstract class WeatherEvent {}

class FetchCurrentWeather extends WeatherEvent {
  final double lat;
  final double lon;
  final String? cityName;
  final String? stateName;

  FetchCurrentWeather({
    required this.lat,
    required this.lon,
    this.cityName,
    this.stateName,
  });
}

class FetchWeatherForecast extends WeatherEvent {
  final double lat;
  final double lon;
  final int days;
  final String? cityName;
  final String? stateName;

  FetchWeatherForecast({
    required this.lat,
    required this.lon,
    this.days = 7,
    this.cityName,
    this.stateName,
  });
}