// ignore: file_names
// lib/screens/seven_day_forecast_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/bloc/weather_bloc.dart';
import 'package:weather_app/bloc/weather_state.dart';
// ignore: unused_import
import 'package:weather_app/models/weather_models.dart'; // Import models

class SevenDayForecastScreen extends StatelessWidget {
  const SevenDayForecastScreen({super.key});

  // Helper to determine the weather icon path based on OpenWeatherMap condition codes
  String _getWeatherIconPath(String condition) {
    // These are placeholder paths. You need to provide your image assets.
    // Ensure you have these images in 'assets/images/' folder.
    if (condition.toLowerCase().contains('rain')) return 'assets/images/small_rain.png';
    if (condition.toLowerCase().contains('clouds')) return 'assets/images/small_cloud.png';
    if (condition.toLowerCase().contains('clear')) return 'assets/images/small_sun.png';
    if (condition.toLowerCase().contains('thunderstorm')) return 'assets/images/small_thunder.png';
    if (condition.toLowerCase().contains('snow')) return 'assets/images/small_snow.png';
    return 'assets/images/small_cloud.png'; // Default
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('7-Day Forecast', style: Theme.of(context).textTheme.headlineSmall),
      ),
      body: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {
          // Dynamic gradient based on weather condition (can be simplified if desired)
          Color startColor = const Color(0xFF8E2DE2); // Default purple
          Color endColor = const Color(0xFF4A00E0);   // Default dark purple

          if (state is WeatherLoaded) {
            if (state.weather.main.toLowerCase().contains('rain') ||
                state.weather.main.toLowerCase().contains('drizzle') ||
                state.weather.main.toLowerCase().contains('thunderstorm')) {
              startColor = const Color(0xFF283593); // Darker blue for rain
              endColor = const Color(0xFF1A237E);
            } else if (state.weather.main.toLowerCase().contains('clear')) {
              startColor = const Color(0xFFFF8C00); // Orange for clear
              endColor = const Color(0xFFFF7043);
            } else if (state.weather.main.toLowerCase().contains('clouds')) {
              startColor = const Color(0xFF42A5F5); // Lighter blue for clouds
              endColor = const Color(0xFF2196F3);
            }
          }

          if (state is WeatherLoading) {
            return Container(
              decoration: BoxDecoration(gradient: LinearGradient(colors: [startColor, endColor], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
              child: const Center(child: CircularProgressIndicator()),
            );
          } else if (state is WeatherError) {
            return Container(
              decoration: BoxDecoration(gradient: LinearGradient(colors: [startColor, endColor], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
              child: Center(child: Text(state.message, style: const TextStyle(color: Colors.red))),
            );
          } else if (state is WeatherLoaded) {
            final weather = state.weather;
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [startColor, endColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Location Bar (as seen in the image for the 3rd screen)
                      Row(
                        children: [
                          Icon(Icons.location_on, color: Colors.white70, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'North America',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white70),
                          ),
                          const Spacer(),
                          Text(
                            'Max: ${weather.tempMaxC.round()}° Min: ${weather.tempMinC.round()}°',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),

                      Text(
                        '7-Days Forecasts',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 20),

                      // 7-Day Forecast Cards (Horizontal Scrollable)
                      SizedBox(
                        height: 150, // Fixed height for horizontal list
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: weather.dailyForecast.length,
                          itemBuilder: (context, index) {
                            final daily = weather.dailyForecast[index];
                            return Card(
                              margin: const EdgeInsets.only(right: 12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Text(
                                      DateFormat('EEE').format(daily.date), // Day of week (Mon, Tue)
                                      style: Theme.of(context).textTheme.bodyLarge,
                                    ),
                                    Image.asset(
                                      _getWeatherIconPath(daily.condition),
                                      height: 50,
                                      width: 50,
                                      fit: BoxFit.contain,
                                    ),
                                    Text(
                                      "${daily.maxTemp.round()}°C",
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 18),
                                    ),
                                    Text(
                                      "${daily.minTemp.round()}°C",
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Air Quality Section
                      Text(
                        'Air Quality',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
                                  const SizedBox(width: 12),
                                  Text(
                                    'All Quality',
                                    style: Theme.of(context).textTheme.headlineSmall,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '3 - Low Health Risk', // Hardcoded from image
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.orangeAccent),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.white70),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'See more',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(decoration: TextDecoration.underline, color: Colors.blueAccent),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Bottom Info Card (Sunrise, Sunset, UV, etc.)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Icon(Icons.wb_sunny, size: 40, color: Colors.yellowAccent),
                                  const SizedBox(height: 8),
                                  Text('Sunrise', style: Theme.of(context).textTheme.bodyMedium),
                                  Text(DateFormat('hh:mm a').format(weather.sunrise), style: Theme.of(context).textTheme.headlineSmall),
                                ],
                              ),
                              Column(
                                children: [
                                  Icon(Icons.nights_stay, size: 40, color: Colors.indigoAccent),
                                  const SizedBox(height: 8),
                                  Text('Sunset', style: Theme.of(context).textTheme.bodyMedium),
                                  Text(DateFormat('hh:mm a').format(weather.sunset), style: Theme.of(context).textTheme.headlineSmall),
                                ],
                              ),
                              Column(
                                children: [
                                  Icon(Icons.brightness_high, size: 40, color: Colors.redAccent),
                                  const SizedBox(height: 8),
                                  Text('UV Index', style: Theme.of(context).textTheme.bodyMedium),
                                  Text('4 Moderate', style: Theme.of(context).textTheme.headlineSmall), // Hardcoded from image
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return const SizedBox.shrink(); // Empty widget if state is not handled
        },
      ),
    );
  }
}
