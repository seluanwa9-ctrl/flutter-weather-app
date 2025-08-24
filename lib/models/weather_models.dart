// lib/models/weather_models.dart

class Weather {
  final String city;
  final double tempC;
  final double tempMaxC;
  final double tempMinC;
  final String main; // e.g., "Clouds", "Rain", "Clear"
  final int conditionCode; // OpenWeatherMap condition code
  final DateTime date;
  final DateTime sunrise;
  final DateTime sunset;
  final List<HourlyForecast> hourlyForecast; // New: Hourly forecast list
  final List<DailyForecast> dailyForecast; // Daily forecast list

  Weather({
    required this.city,
    required this.tempC,
    required this.tempMaxC,
    required this.tempMinC,
    required this.main,
    required this.conditionCode,
    required this.date,
    required this.sunrise,
    required this.sunset,
    required this.hourlyForecast,
    required this.dailyForecast,
  });
}

class DailyForecast {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String condition; // e.g., "Clouds", "Rain"
  DailyForecast(this.date, this.minTemp, this.maxTemp, this.condition);
}

class HourlyForecast { // New: Model for hourly data
  final DateTime time;
  final double temp;
  final String condition;
  HourlyForecast(this.time, this.temp, this.condition);
}
