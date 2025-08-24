// lib/data/static_weather_repository.dart

import '../models/weather_models.dart';

class StaticWeatherRepository {
  Future<Weather> fetchWeather(String city) async {
    // Simulate a network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Dummy data for Addis Ababa, replicating image data as much as possible
    // Note: OpenWeatherMap codes are used for icons, even with dummy data
    return Weather(
      city: city,
      tempC: 19.0, // Matches image
      tempMaxC: 24.0, // Matches image
      tempMinC: 18.0, // Matches image
      main: "Rain", // Matches image, for gradient color
      conditionCode: 500, // Code for moderate rain (matches image icon)
      date: DateTime.parse("2025-07-21 10:00:00"), // Matches image date
      sunrise: DateTime.parse("2025-07-21 05:28:00"), // Matches image
      sunset: DateTime.parse("2025-07-21 19:23:00"), // Matches image
      hourlyForecast: [
        HourlyForecast(DateTime.parse("2025-07-21 10:00:00"), 19.0, "Rain"),
        HourlyForecast(DateTime.parse("2025-07-21 11:00:00"), 18.0, "Rain"),
        HourlyForecast(DateTime.parse("2025-07-21 12:00:00"), 18.0, "Rain"),
        HourlyForecast(DateTime.parse("2025-07-21 13:00:00"), 19.0, "Clouds"),
        HourlyForecast(DateTime.parse("2025-07-21 14:00:00"), 20.0, "Clouds"),
        HourlyForecast(DateTime.parse("2025-07-21 15:00:00"), 21.0, "Clear"),
        HourlyForecast(DateTime.parse("2025-07-21 16:00:00"), 20.0, "Clear"),
        HourlyForecast(DateTime.parse("2025-07-21 17:00:00"), 19.0, "Clear"),
        HourlyForecast(DateTime.parse("2025-07-21 18:00:00"), 18.0, "Clear"),
      ],
      dailyForecast: [
        DailyForecast(DateTime.parse("2025-07-22"), 15.0, 25.0, "Clear"), // Mon (next day after July 21st)
        DailyForecast(DateTime.parse("2025-07-23"), 16.0, 24.0, "Clouds"), // Tue
        DailyForecast(DateTime.parse("2025-07-24"), 14.0, 22.0, "Rain"), // Wed
        DailyForecast(DateTime.parse("2025-07-25"), 17.0, 26.0, "Thunderstorm"), // Thu
        DailyForecast(DateTime.parse("2025-07-26"), 13.0, 20.0, "Snow"), // Fri (example)
        DailyForecast(DateTime.parse("2025-07-27"), 18.0, 28.0, "Clear"), // Sat
        DailyForecast(DateTime.parse("2025-07-28"), 16.0, 25.0, "Clouds"), // Sun
      ],
    );
  }
}
